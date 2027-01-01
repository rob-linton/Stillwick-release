"""Compare all four MLX Metal budgets with an independent exhaustive CPU run."""
from pathlib import Path
import subprocess
import sys
import tempfile
import time

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(HERE.parents[1] / "Language"))
import mlx.core as mx
import research_grid as grid


def examples():
    quiet = dict(closed=0, orders=0, finished=0, worn=0, repairs=0, exposed=0,
                 homes=16, cushion=16, waiting=0, struggling=0, repeated=0)
    worst = dict(closed=384, orders=3, finished=10, worn=8, repairs=10, exposed=64,
                 homes=64, cushion=0, waiting=10, struggling=64, repeated=64,
                 ownMargin=-384, community={"g": 85}, correction=-19)
    mixed = [dict(quiet, closed=2 * n, orders=n % 4, finished=n % 8, worn=n % 9,
                  repairs=n % 8 // 2, exposed=n % 4, cushion=16 - n % 6, waiting=n % 3)
             for n in range(30)]
    # Bracket the last day of each horizon. Late shocks must not alter
    # earlier checkpoints. A recovered household keeps its earlier stress.
    fixtures = {
        "Quiet": [quiet] * 30,
        "Worst": [worst] * 30,
        "Spring": mixed,
        "Autumn": mixed[::-1],
        "Restock": [quiet] * 2 + [dict(quiet, finished=8, repairs=8), worst] + [quiet] * 26,
        "Pantry": [quiet] * 3 + [dict(quiet, exposed=6, cushion=14)] * 4 + [quiet] * 23,
        "Work": [quiet] * 7 + [dict(quiet, waiting=4, finished=3)] * 7 + [quiet] * 16,
        "Relief": [quiet] * 14 + [dict(quiet, exposed=7, cushion=13)] * 16,
    }
    return [dict(title=name, days=days) for name, days in fixtures.items()]


def oracle(paths):
    # Define a separate wire order to catch mismatches in the Metal path.
    fields = "homes cushion exposed waiting orders finished repairs worn closed".split()
    data = [str(len(paths))]
    for path in paths:
        data.extend(" ".join(str(d[k]) for k in fields) for d in path["days"])
    with tempfile.TemporaryDirectory(prefix="stillwick-grid-") as tmp:
        exe = Path(tmp) / "reference"
        subprocess.run(["xcrun", "clang++", "-std=c++17", "-O3", "-Wall", "-Wextra",
                        str(HERE / "grid_reference.cpp"), "-o", str(exe)], check=True)
        text = subprocess.check_output([str(exe)], input="\n".join(data) + "\n", text=True)
    rows = [list(map(int, s.split())) for s in text.splitlines()]
    assert len(rows) == 4 * len(paths) and all(len(row) == 13 for row in rows)
    return [rows[i::4] for i in range(4)]


def invalid(paths):
    a, b = paths[:2]
    bad = [[], [a], paths + [dict(a, title="Ninth")], [a, a],
           [a, dict(b, title="")], [a, dict(b, title="x" * 97)],
           [a, dict(b, title="New\nLine")], [a, dict(b, days=b["days"][:-1])],
           [a, dict(b, days=b["days"] * 2)]]
    for values in (dict(closed=True), dict(orders=4), dict(worn=-1), dict(finished=1.5),
                   dict(exposed=17), dict(cushion=17), dict(repairs=1), dict(closed=385),
                   dict(waiting=11), dict(ownMargin=-385), dict(ownMargin=385)):
        days = a["days"][:-1] + [dict(a["days"][-1], **values)]
        bad.append([a, dict(b, days=days)])
    for malformed in bad:
        try:
            grid.scores(malformed, 10)
        except ValueError:
            continue
        raise AssertionError(f"Unexpectedly accepted malformed input {malformed[-1:]}")
    return len(bad)


def main():
    if not __debug__:
        raise RuntimeError("Run the review without Python optimisation")
    assert mx.metal.is_available() and mx.default_device() == mx.gpu
    paths = examples()
    rejected = invalid(paths)
    reference = oracle(paths)
    for seconds, i in ((4.999, 0), (5, 1), (6.999, 1), (7, 2), (8.999, 2), (9, 3)):
        expected = reference[i]
        count = (262144, 1048576, 2097152, 4194304)[i]
        start = time.monotonic()
        actual = grid.scores(paths, seconds)
        elapsed = time.monotonic() - start
        assert actual == expected, (seconds, actual, expected)
        assert actual[0] == [count] + [count, 0, 0] * 4
        print(f"{seconds:g}s budget, {len(paths)} × {count:,} cases exact in {elapsed:.3f}s")
    assert actual[1][12] >= 384 * 30 * count > 2**31
    assert actual[1][3] > 2**31 and actual[2] != actual[3]
    assert actual[6][6] == 0 < actual[6][9] and actual[7][8] == 0 < actual[7][11]
    assert grid.scores(paths[::-1], 12) == actual[::-1]
    assert grid.scores(paths[:2], 12) == actual[:2]
    report = grid.comparison(paths, actual)
    assert "Quiet 0/0/0 0/0/0 0/0/0 0/0/0" in report
    assert "Worst 1152/30/" in report and "11520/300/" in report and "64/85/10/-384/-19" in report
    print(f"Full worst-case lost total {actual[1][12]:,}. {rejected} invalid inputs rejected.")
    print(f"Reordered and two-path batches matched. MLX peak {mx.get_peak_memory() / 1048576:.1f} MiB.")


if __name__ == "__main__":
    main()
