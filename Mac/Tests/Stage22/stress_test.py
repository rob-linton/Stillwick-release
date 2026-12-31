"""Count every case independently with Python integers, including both shocks."""
import itertools
import sys
import time
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "Language"))
import mlx.core as mx
import policy_stress as trial


def scalar(days):
    counts = [0] * 9
    for cart, crew, wear, food, lost, help_level in itertools.product(range(8), repeat=6):
        for parts, demand in itertools.product(range(2), repeat=2):
            queue = closures = 0
            harmed = False
            for i, day in enumerate(days):
                load = day["orders"] * cart + day["finished"] * crew + day["worn"] * wear
                if parts and i < 3:
                    load += 6 * day["repairs"]
                queue = max(0, queue + load // 12 - (14 - cart - crew) // 7)
                closures += day["closed"] + min(96, queue * 12)
                pantry = food + int(i >= 3 and demand)
                income = (day["homes"] - day["cushion"]) * lost
                margin = day["homes"] + day["cushion"] * help_level - pantry * day["exposed"]
                if income + day["waiting"] * crew > margin:
                    harmed = True
                if i in (2, 6, 13):
                    start = {2: 0, 6: 3, 13: 6}[i]
                    counts[start] += queue == 0
                    counts[start+1] += harmed
                    counts[start+2] += closures
    return [1048576] + counts


assert mx.metal.is_available() and mx.default_device() == mx.gpu
quiet = dict(closed=0, exposed=0, orders=0, waiting=0, worn=0, cushion=8, homes=8, finished=0,
             repairs=0, repeated=0, struggling=0)
busy = dict(quiet, closed=40, exposed=1, orders=1, waiting=1, worn=2, cushion=6, finished=2, repairs=1)
days = [busy, quiet, busy, dict(busy, exposed=2), quiet, quiet, busy] * 2
paths = [dict(title="Ordinary queue", days=days), dict(title="Repair reserve", days=[quiet]*14)]
start = time.monotonic()
rows = trial.scores(paths, 12.5)
print("Metal seconds", round(time.monotonic()-start, 3), "peak MLX MiB", mx.get_peak_memory()//1048576, flush=True)
assert trial.scores(paths[::-1], 12.5) == rows[::-1]
assert trial.scores(paths, 7)[0][0] == 524288 and trial.scores(paths, 5)[0][0] == 262144
assert rows[1] == [1048576]+[1048576,0,0]*3
assert len(trial.comparison(paths, rows)) < 1024
for bad in [paths[:1], paths * 2, paths[:1]+[dict(title="b", days=days[:3])],
            paths[:1]+[dict(title="b", days=[dict(quiet, ownMargin=True)]*14)]]:
    try:
        trial.scores(bad, 12)
    except ValueError:
        pass
    else:
        raise AssertionError("Malformed paths admitted")
assert rows[0] == scalar(days)
print("All three horizons matched 1,048,576 integer stress cases and an all-clear control.", rows[0])
