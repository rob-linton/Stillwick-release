"""One audible-to-neighbours, text-only turn from public facts.

No private prompt, draft, name, profile or free-form previous text is an input.
The caller has already committed to an action index. Closing a turn late can
only omit its wording. Neither the ledger nor the next prompt executes prose.
"""
import time


def speak(cue, choice, aim, tokenizer, forward, next_token, room, deadline, report):
    directions = cue["asks"][choice]
    ask = directions.get(aim, directions.get("any"))
    if not ask or room < 12 or time.monotonic() > deadline - 2.3:
        return None
    instructions = ("Speak as a villager in one English sentence under ten words. "
                    "Say the specific action plainly. No greetings, names, places or dates.")
    tone = cue["tone"] if "Say yes" not in ask else "warm"
    direction = f'{cue["topic"]} Be {tone}. {ask}'
    text = tokenizer.apply_chat_template(
        [{"role": "system", "content": instructions}, {"role": "user", "content": direction}],
        tokenize=False, add_generation_prompt=True, enable_thinking=False)
    ids = tokenizer.encode(text, add_special_tokens=False)
    if len(ids) > 192:
        return None
    logits = forward(ids)
    tokens = []
    start = time.monotonic()
    report(len(ids), 0, 0)
    for _ in range(min(28, room)):
        if time.monotonic() > deadline - 0.5:
            return None
        token = next_token(logits)
        if token in tokenizer.eos_token_ids:
            break
        tokens.append(token)
        line = tokenizer.decode(tokens).strip().strip('"“”')
        complete = line.endswith("?") if "Ask a question" in ask else line.endswith((".", "?", "!"))
        if complete:
            report(len(ids), len(tokens), time.monotonic() - start)
            return line
        logits = forward([token])
        report(len(ids), len(tokens), time.monotonic() - start)
    return None
