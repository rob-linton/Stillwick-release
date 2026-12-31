"""Stress a resident's options on the same 8,192 hypothetical conditions.

These are sensitivity counts under an explicit grid, never fitted odds.
No choice is ruled out, approved or settled here.
"""
import mlx.core as mx


def scores(facts, count):
    actions = facts["actions"]
    if len(actions) != count or not 2 <= count <= 9:
        raise ValueError()
    rows = [a for a in actions if a]
    if not rows:
        raise ValueError()
    for field, upper in (("reliability", 100), ("willingness", 100), ("portions", 1), ("coins", 1)):
        if any(type(a[field]) is not int or not 0 <= a[field] <= upper for a in rows):
            raise ValueError()
    if any(type(facts[k]) is not int or not 0 <= facts[k] <= 8 for k in ("spare", "savings")):
        raise ValueError()

    # 32 attendance thresholds, 16 willingness thresholds, and 0..3
    # additional calls on each of our two reserves. Compare bin midpoints
    # in integer arithmetic so the independent scalar oracle is exact.
    def column(key):
        return mx.array([a[key] for a in rows])[:, None]
    grid = mx.arange(8192)
    present = ((grid % 32) * 2 + 1) * 100 <= column("reliability") * 64
    willing = (((grid // 32) % 16) * 2 + 1) * 100 <= column("willingness") * 32
    food, cost = column("portions"), column("coins")
    enough = (food == 0) | (food + (grid // 512) % 4 <= facts["spare"])
    solvent = (cost == 0) | (cost + grid // 2048 <= facts["savings"])
    passed = mx.sum(present & willing & enough & solvent, axis=1)
    values = iter(passed.tolist())
    return [next(values) if a else None for a in actions]
