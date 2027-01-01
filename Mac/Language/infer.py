"""One local MLX session for one Stillwick owner. stdin / stdout only."""
import json
import os
import random
from pathlib import Path
import sys
import time

os.environ.update(HF_HUB_OFFLINE="1", TRANSFORMERS_OFFLINE="1", HF_HUB_DISABLE_TELEMETRY="1",
                  TOKENIZERS_PARALLELISM="false", HF_HUB_DISABLE_PROGRESS_BARS="1")

AIMS = ["provide", "connect", "learn", "support", "create"]
SYSTEM = ("Plan one decision in a village. Respect the stated viewpoint. Weigh their needs, "
          "recent experiences and commitments. Never assume someone else's feelings. "
          "Write one short sentence about the chosen action and a realistic next intention. "
          "Use only the offered actions.")

REFLECT = ("Take one resident's point of view in a village. Use only the supplied memories "
           "and observations. Other people's feelings and plans are unknown. Weigh the "
           "evidence for two offered responses, a consequence for tomorrow and a practical "
           "next intention. Write up to three short sentences. Never invent an event, "
           "conversation, debt or promise. Choose only from the offered actions.")

def emit(**fields):
    # Snapshot the allocator only at model and inference boundaries. Read
    # active first so peak also covers this sample. Both values are MiB.
    fields["activeMB"] = mx.get_active_memory() // (1024 * 1024)
    fields["memoryMB"] = mx.get_peak_memory() // (1024 * 1024)
    print(json.dumps(fields, separators=(",", ":")), flush=True)

def plan(request, model, tokenizer):
    began = time.monotonic()
    reflection = request.get("reflection", False)
    budget = request.get("budgetMillis", 12000) / 1000
    deadline = began + min(13, budget)
    public = request.get("dialogue")
    reserve = 3.4 if public and budget >= 8 else 1.0
    reasoning_limit = max(10, request["tokens"] - (22 if reserve > 2 else 0))
    options = request["options"]
    if not 2 <= len(options) <= 9 or len(set(options)) != len(options):
        raise ValueError()
    # Reorder on each opportunity so the same person does not always get A.
    order = list(range(len(options)))
    random.Random(request["id"]).shuffle(order)
    letters = "ABCDEFGHI"[:len(options)]
    menu = "\n".join(letter + ". " + options[index] for letter, index in zip(letters, order))
    civic = request.get("civic")
    stress = None
    policy = request.get("policy")
    extended = bool(policy) and len(policy[0]["days"]) == 14
    research = request.get("review", False)
    stage = None
    if research and (not reflection or civic or public or request.get("forecast")):
        raise ValueError()
    if policy is not None:
        if civic or public or request.get("forecast") or not reflection:
            raise ValueError()
        reserve = 1.9
        if research:
            emit(id=request["id"], phase="thinking", stage="Stress testing", input=0, output=0,
                 milliseconds=round(1000 * (time.monotonic() - began)), tenthsPerSecond=0)
            stress = research_grid.scores(policy, budget)
            menu += research_grid.comparison(policy, stress)
        elif extended:
            stress = policy_stress.scores(policy, budget)
            menu += policy_stress.comparison(policy, stress)
        else:
            stress = policy_scores(policy)
            menu += policy_comparison(policy, stress)
    if civic:
        # Comparison rows add prefill and a project can run alongside
        # another GPU client. Reserve the two constrained selections.
        reserve = 1.65
        if public or request.get("forecast") or not reflection:
            raise ValueError()
        menu += comparison(civic, order, letters)
    if request.get("forecast"):
        passed = scores(request["forecast"], len(options))
        grid = ", ".join(f"{letter} {passed[index]}" for letter, index in zip(letters, order)
                         if passed[index] is not None)
        menu += ("\nUnder stress, plans clearing attendance, consent and reserve checks "
                 "out of 8192 scenarios (estimates only, not odds): " + grid + ".")
    messages = [{"role": "system", "content": review.SYSTEM if research else REFLECT if reflection else SYSTEM},
                {"role": "user", "content": request["context"] + "\n" + menu}]
    chat = tokenizer.apply_chat_template(messages, tokenize=False, add_generation_prompt=True,
                                         enable_thinking=False)
    def encode(text):
        return tokenizer.encode(text, add_special_tokens=False)
    prompt = encode(chat)
    if not 1 <= len(prompt) <= (2048 if research else 1536):
        raise ValueError()
    cache = make_prompt_cache(model)
    def forward(ids):
        logits = model(mx.array([ids]), cache=cache)[0, -1]
        mx.eval(logits)
        return logits
    count = rate = extra_input = 0
    def report(phase, **fields):
        emit(id=request["id"], phase=phase, stage=stage, input=len(prompt) + extra_input, output=count,
             milliseconds=round(1000 * (time.monotonic() - began)), tenthsPerSecond=rate, **fields)
    stage = "Resident" if research else None
    report("thinking")
    for offset in range(0, len(prompt), 256):
        logits = forward(prompt[offset:offset+256])
        report("thinking")
    # The draft exists only in this request's KV cache. Neither its bytes
    # nor its tokens can be read back from a log, save, or the wire.
    stops = set(encode(".") + encode("!"))
    # Ask for the strongest alternative even if the initial response ends
    # early. Reuse the private KV cache and share one token and time budget.
    # Fixed cues are excluded from measured generation speed.
    cues = ("My first choice and its strongest reason:",
            "\nThe best alternative and what I risk by ignoring it:",
            "\nAfter weighing both, what I can reasonably do tomorrow:") if reflection else ("",)
    # On a free slot use spare capacity to check whether the proposed
    # choice can coexist with other obligations or should be delayed.
    if civic:
        cues = ("What the village needs and what I can afford:",
                "\nMy strongest objection and the competing use of my resources:",
                "\nWhich terms could work, including the cost of waiting:")
    if policy is not None:
        cues = ("How the options affect households and services:",
                "\nHow the forecast could fail, including who bears the cost:",
                "\nWhich rule I would support or question and why:")
    if extended:
        cues = ("Which option fits my values and the measured trade-off?",
                "\nThe strongest objection another household could raise:",
                "\nWhat terms would resolve it? What evidence would change my mind?",
                "\nThe specific action I can defend now:")
    if public and reasoning_limit >= 68:
        cues = cues[:2] + ("\nBased on past outcomes, how might the other person respond and what could go wrong?",) + cues[2:]
    if reflection and not public and reasoning_limit >= 68:
        cues = cues[:-1] + ("\nEvidence I might be misreading and what would change my mind:",) + cues[-1:]
    # If the full window is available, use it to identify a concrete
    # signal for re-evaluating this choice at the next opportunity.
    if reflection and reasoning_limit >= 82:
        cues += ("\nOne observable outcome that would make me reconsider:",)
    if research:
        cues = tuple(cue for _, cue in review.PASSES)
    decoding = 0.0
    for index, cue in enumerate(cues):
        if index and time.monotonic() >= deadline - reserve - 0.35:
            break
        if research:
            stage = review.PASSES[index][0]
            report("thinking")
        if cue:
            logits = forward(encode(cue))
        decode = time.monotonic()
        allowance = (reasoning_limit - count) // (len(cues) - index)
        for step in range(allowance):
            token = int(mx.argmax(logits).item())
            if token in tokenizer.eos_token_ids:
                break
            logits = forward([token])
            count += 1
            rate = round(count * 10 / (decoding + time.monotonic() - decode))
            if (civic or policy is not None) and count >= 4:
                reserve = min(2.5, max(1.35, 0.65 + 84 / max(1, rate)))
            elif reserve > 2 and count >= 4:
                # Size the separate voice pass for this GPU under its current
                # load. Under contention shorten private draft first.
                reserve = min(5.0, max(3.15, 1.75 + 200 / max(1, rate)))
            if count % 4 == 0:
                report("thinking")
            if step >= (18 if reflection else 11) and token in stops:
                break
            # Reserve time for the two constrained choices and the pipe reply.
            # Swift independently enforces the request deadline.
            if time.monotonic() >= deadline - reserve:
                break
        decoding += time.monotonic() - decode

    # Continue the same draft with two closed vocabularies. Free-form
    # completion text never becomes a command, a memory or an identity.
    def select(prefix, choices):
        ids = [encode(" " + item) for item in choices]
        if any(len(item) != 1 for item in ids):
            raise ValueError()
        logits = forward(encode(prefix))
        scores = logits[mx.array([item[0] for item in ids])]
        if not mx.all(mx.isfinite(scores)).item():
            raise ValueError()
        return int(mx.argmax(scores).item())

    if research:
        stage = "Decision"
        report("thinking")
    choice = select("\nChosen action letter:", letters)
    aim = select(" " + letters[choice] + "\nNext intention (A provide, B connect, C learn, D support, E create). Letter:", "ABCDE")
    argument = None
    if order[choice] in (request.get("debates") or []):
        code = select(" " + "ABCDE"[aim] + "\nWhich public concern do I raise? "
                      "A closed facilities, B repeat contributors, C food shortages, D failed plans. Letter:", "ABCD")
        argument = ["access", "contributions", "food", "delivery"][code]
    # Report the idle allocation after dropping the per-request draft.
    del logits, cache
    selected = order[choice]
    line = None
    if public:
        # A second, empty cache. Only a typed request and the public choice
        # are passed to the dialogue module. Never decode the earlier draft.
        cache = make_prompt_cache(model)
        drafted = count
        def advance(inputs, produced, seconds):
            nonlocal count, extra_input, rate
            extra_input = inputs
            count = drafted + produced
            if seconds > 0:
                rate = round(count * 10 / (decoding + seconds))
            if produced % 4 == 0:
                report("thinking")
        line = speak(public, selected, AIMS[aim], tokenizer, forward, lambda x: int(mx.argmax(x).item()),
                     request["tokens"] - count, deadline, advance)
        del cache
    report("ready", choice=selected, aim=AIMS[aim], line=line, stress=stress, argument=argument)

def serve():
    path = Path(sys.argv[1]).resolve(strict=True)
    if path.name not in ("Qwen3-8B-4bit", "Qwen3-14B-4bit") or not path.is_dir():
        raise ValueError()
    config = json.loads((path / "config.json").read_text())
    if config["model_type"] != "qwen3" or config["quantization"]["bits"] != 4:
        raise ValueError()
    if mx.default_device() != mx.gpu or not mx.metal.is_available():
        raise RuntimeError()
    mx.set_cache_limit(256 * 1024 * 1024)
    model, tokenizer = load(str(path), tokenizer_config={"local_files_only": True, "trust_remote_code": False})
    emit(phase="ready", id=0, input=0, output=0, milliseconds=0, tenthsPerSecond=0)
    while line := sys.stdin.buffer.readline(98305):
        if len(line) > 98304 or not line.endswith(b"\n"):
            raise ValueError()
        request = json.loads(line)
        if (not 1 <= request["tokens"] <= 128 or request["id"] <= 0
                or not 0 < request.get("budgetMillis", 12000) <= 13000
                or not isinstance(request.get("reflection", False), bool)):
            raise ValueError()
        plan(request, model, tokenizer)

if __name__ == "__main__":
    import mlx.core as mx
    from mlx_lm import load
    from mlx_lm.models.cache import make_prompt_cache
    # Python runs in isolated mode. Import only the bundled sibling.
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from dialogue import speak
    from forecast import scores
    from civic import comparison
    import policy_stress
    import research_grid
    import review
    from policy import comparison as policy_comparison, scores as policy_scores
    serve()
