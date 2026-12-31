"""Run with the pinned local MLX environment. No model or village required."""
from itertools import product
from pathlib import Path
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "Language"))
from civic import mx, scores, comparison


def scalar(case, row):
    # Independent enumeration. A repair requires no construction fund.
    viable = strain = 0
    pressure = case["competition"]
    def delivers(key, shock):
        return row[key] == -1 or shock + pressure < 2 + case["coordination"] // 25 + 3 * row[key] + row["later"] * (-1 if key == "workers" else 1)
    for attendance, cash, materials, craft, expense, hours in product(
            (-1, -1, 0, 0, 1, 1, 2, 2), range(8), range(8), range(8), range(4), range(4)):
        if ((row["personalCost"] and case["cushion"] + row["later"] <= expense) or
                (row["personalShift"] and hours >= 3 - pressure)):
            strain += 1
            continue
        votes = row["supporters"] + attendance
        if not row["open"] or votes < 3 or votes <= row["objections"]:
            continue
        if delivers("funds", cash) and delivers("supplies", materials) and delivers("workers", craft):
            viable += 1
    return [viable, strain]


assert mx.metal.is_available() and mx.default_device() == mx.gpu
start = dict(supporters=2, objections=1, funds=0, supplies=0, workers=0,
             personalCost=0, personalShift=0, later=0, open=1)
rows = [start, dict(start, open=0), dict(start, supporters=3, workers=1, personalShift=1),
        dict(start, supporters=4, funds=-1, later=1, supplies=1, personalCost=1),
        dict(start, supporters=4, objections=5, funds=1, supplies=1, workers=1)]
for trust, cushion, pressure in [(0, 1, 0), (67, 2, 1), (100, 8, 3), (49, 0, 2)]:
    case = dict(coordination=trust, cushion=cushion, competition=pressure, actions=rows)
    expected = [scalar(case, row) for row in rows]
    assert scores(case, len(rows)) == expected
    shuffled = comparison(case, [3, 1, 2, 4, 0], "ABCDE")
    assert f"A {expected[3][0]}/{expected[3][1]}" in shuffled
    assert f"E {expected[0][0]}/{expected[0][1]}" in shuffled
for bad in [dict(case, cushion=-1), dict(case, coordination=True), dict(case, actions=[start]),
            dict(case, actions=rows[:4]+[dict(start, workers=4)])]:
    try:
        scores(bad, 5)
        raise AssertionError("invalid input accepted")
    except ValueError:
        pass
print("MLX Metal agreed with scalar counts on 20 menu rows × 65,536 scenarios. Reordered and malformed input checked.")
