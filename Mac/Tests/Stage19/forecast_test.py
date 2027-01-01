"""Independent scalar oracle for the MLX stress grid. No model required."""
from pathlib import Path
from itertools import product
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "Language"))
from forecast import mx, scores


def scalar(action, food, money):
    if action is None:
        return None
    kept = 0
    for visit, agree, meals, bills in product(range(32), range(16), range(4), range(4)):
        if (visit + 0.5) / 32 > action["reliability"] / 100:
            continue
        if (agree + 0.5) / 16 > action["willingness"] / 100:
            continue
        if action["portions"] and food - meals < 1:
            continue
        if action["coins"] and money - bills < 1:
            continue
        kept += 1
    return kept


assert mx.metal.is_available() and mx.default_device() == mx.gpu
actions = [None] + [dict(reliability=r, willingness=w, portions=f, coins=c)
                    for r, w, f, c in [(0, 100, 1, 0), (50, 50, 0, 0), (66, 32, 1, 0), (90, 25, 0, 1),
                                       (100, 100, 0, 0), (100, 100, 0, 1), (100, 100, 1, 0), (56, 81, 1, 1)]]
for spare, savings in product(range(5), repeat=2):
    facts = dict(spare=spare, savings=savings, actions=actions)
    expected = [scalar(x, spare, savings) for x in actions]
    assert scores(facts, 9) == expected
    assert scores(dict(facts, actions=actions[::-1]), 9) == expected[::-1]
    assert expected[5] == 8192 and expected[6] == savings * 2048 and expected[7] == spare * 2048
print("MLX Metal and scalar oracle agree across 25 reserve pairs, two action orders and 8,192 scenarios per plan")
