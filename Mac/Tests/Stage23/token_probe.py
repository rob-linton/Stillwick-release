"""Optional end-to-end tokenizer and Metal test. No weights or language generation."""
import json
from pathlib import Path
import sys
import time

sys.path.insert(0, str(Path(__file__).parent))
import infer
import research_grid
import review
from transformers import AutoTokenizer
import mlx.core as mx

infer.review, infer.research_grid, infer.mx = review, research_grid, mx
infer.make_prompt_cache = lambda model: []
tokenizer = AutoTokenizer.from_pretrained(sys.argv[1], local_files_only=True, trust_remote_code=False)


class Tokens:
    eos_token_ids = {tokenizer.eos_token_id}

    def apply_chat_template(self, *args, **kwargs):
        return tokenizer.apply_chat_template(*args, **kwargs)

    def encode(self, *args, **kwargs):
        return tokenizer.encode(*args, **kwargs)


def scripted(ids, cache):
    # Equal logits always pick the first allowed letter. Never export speed
    # from this deliberate stub as a measurement of language inference.
    time.sleep(0.003)
    return mx.zeros((1, 1, len(tokenizer)))


infer.emit(phase="ready", id=0, input=0, output=0, milliseconds=0, tenthsPerSecond=0)
for line in sys.stdin.buffer:
    job = json.loads(line)
    assert job["review"] and 2 <= len(job["policy"]) <= 8 and len(line) <= 98304
    infer.plan(job, scripted, Tokens())
