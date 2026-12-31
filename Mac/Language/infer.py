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
    deadline = began + min(12, budget)
    options = request["options"]
    if not 2 <= len(options) <= 9 or len(set(options)) != len(options):
        raise ValueError()
    # Reorder on each opportunity so the same person does not always get A.
    order = list(range(len(options)))
    random.Random(request["id"]).shuffle(order)
    letters = "ABCDEFGHI"[:len(options)]
    menu = "\n".join(letter + ". " + options[index] for letter, index in zip(letters, order))
    messages = [{"role": "system", "content": REFLECT if reflection else SYSTEM},
                {"role": "user", "content": request["context"] + "\n" + menu}]
    chat = tokenizer.apply_chat_template(messages, tokenize=False, add_generation_prompt=True,
                                         enable_thinking=False)
    def encode(text):
        return tokenizer.encode(text, add_special_tokens=False)
    prompt = encode(chat)
    if not 1 <= len(prompt) <= 1536:
        raise ValueError()
    cache = make_prompt_cache(model)
    def forward(ids):
        logits = model(mx.array([ids]), cache=cache)[0, -1]
        mx.eval(logits)
        return logits
    count = rate = 0
    def report(phase, **fields):
        emit(id=request["id"], phase=phase, input=len(prompt), output=count,
             milliseconds=round(1000 * (time.monotonic() - began)), tenthsPerSecond=rate, **fields)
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
    decoding = 0.0
    for index, cue in enumerate(cues):
        if index and time.monotonic() >= deadline - 1.8:
            break
        if cue:
            logits = forward(encode(cue))
        decode = time.monotonic()
        allowance = (request["tokens"] - count) // (len(cues) - index)
        for step in range(allowance):
            token = int(mx.argmax(logits).item())
            if token in tokenizer.eos_token_ids:
                break
            logits = forward([token])
            count += 1
            rate = round(count * 10 / (decoding + time.monotonic() - decode))
            if count % 4 == 0:
                report("thinking")
            if step >= 11 and token in stops:
                break
            # Reserve time for the two constrained choices and the pipe reply.
            # Swift independently enforces the request deadline.
            if time.monotonic() >= deadline - 1.2:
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

    choice = select("\nChosen action letter:", letters)
    aim = select(" " + letters[choice] + "\nNext intention (A provide, B connect, C learn, D support, E create). Letter:", "ABCDE")
    # Report the idle allocation after dropping the per-request draft.
    del logits, cache
    report("ready", choice=order[choice], aim=AIMS[aim])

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
    while line := sys.stdin.buffer.readline(16385):
        if len(line) > 16384 or not line.endswith(b"\n"):
            raise ValueError()
        request = json.loads(line)
        if (not 1 <= request["tokens"] <= 128 or request["id"] <= 0
                or not 0 < request.get("budgetMillis", 12000) <= 12000
                or not isinstance(request.get("reflection", False), bool)):
            raise ValueError()
        plan(request, model, tokenizer)

if __name__ == "__main__":
    import mlx.core as mx
    from mlx_lm import load
    from mlx_lm.models.cache import make_prompt_cache
    serve()
