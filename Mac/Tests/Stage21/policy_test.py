"""Compare the Metal batch to independent, exhaustive integer enumeration."""
from itertools import product
from pathlib import Path
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "Language"))
from policy import COUNT, comparison, mx, scores


def scalar(days):
    total = [0, 0, 0]
    for delivery, absence, weather, meals, wages, help_level in product(range(8), repeat=6):
        extra = 0
        risk = False
        for day in days:
            work = (delivery * day["orders"] + absence * day["finished"] + weather * day["worn"])
            extra += work // 12
            extra = max(0, extra - (14 - delivery - absence) // 7)
            total[2] += day["closed"] + min(extra, 8) * 12
            margins = (day["homes"] + day["cushion"] * help_level - meals * day["exposed"]
                       - (day["homes"] - day["cushion"]) * wages - absence * day["waiting"])
            if margins < 0:
                risk = True
        total[0] += int(extra == 0)
        total[1] += int(risk)
    return total


assert mx.metal.is_available() and mx.default_device() == mx.gpu and COUNT == 262144
a = dict(closed=23, exposed=1, waiting=2, orders=1, finished=1, worn=1, cushion=8, homes=10)
b = dict(a, closed=0, worn=0, waiting=0, orders=0, finished=0, exposed=0, cushion=10)
c = dict(a, closed=384, worn=8, waiting=5, orders=2, finished=3, exposed=10, cushion=1)
paths = [dict(title=t, days=list(d)) for t, d in zip(
    ("Ordinary queue", "Repair reserve", "Maintenance first", "Winter stores", "Rotate between streets"),
    ((a,a,a), (b,b,b), (c,c,c), (a,b,c), (c,b,a)))]
actual = scores(paths)
expected = [scalar(row["days"]) for row in paths]
assert actual == expected and actual[1] == [COUNT, 0, 0]
assert scores(paths[::-1]) == actual[::-1]
assert "Ordinary queue: 3 finished, 69 closed" in comparison(paths, actual)
for malformed in [paths[:1], paths + paths, paths[:1] + [dict(title="Bad", days=[a, a, dict(a, homes=0)])],
                  paths[:1] + [dict(title="Bad", days=[a, a, dict(a, closed=True)])]]:
    try:
        scores(malformed)
        raise AssertionError("Malformed sensitivity data accepted")
    except ValueError:
        pass
print("MLX Metal matched every scalar count across 5 paths × 262,144 stresses.",
      "Order, malformed rows, cumulative backlog and strain checked. MLX peak MiB", mx.get_peak_memory() // 1048576)
