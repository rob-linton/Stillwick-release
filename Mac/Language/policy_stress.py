"""Matched, cumulative stress counts at three policy horizons on MLX Metal.

Keep paths separate and evaluate one 262144-cell block at a time. The
largest possible single reduction fits in int32 even after 14 days.
"""
import mlx.core as mx
from policy import LIMITS

BLOCK = 8 ** 6
HORIZONS = (3, 7, 14)


def validate(paths, days=14, maximum=5):
    if not isinstance(paths, list) or not 2 <= len(paths) <= maximum:
        raise ValueError("policy count")
    limits = dict(LIMITS, struggling=64, repeated=64, repairs=10)
    names = set()
    for path in paths:
        name = path["title"]
        if (not isinstance(name, str) or not name.isprintable() or not 1 <= len(name) <= 96
                or name in names or len(path["days"]) != days):
            raise ValueError("policy path")
        names.add(name)
        for d in path["days"]:
            if any(type(d[k]) is not int or not 0 <= d[k] <= v for k, v in limits.items()):
                raise ValueError("daily bounds")
            if max(d["cushion"], d["exposed"]) > d["homes"] or d["repairs"] > d["finished"]:
                raise ValueError("population or repairs")
            margin = d.get("ownMargin", 0)
            if type(margin) is not int or not -384 <= margin <= 384:
                raise ValueError("speaker margin")


def batch(days, axes, shock):
    cart, crew, wear, pantry, earnings, relief = axes
    # The last two binary dimensions represent a temporary parts shortage
    # and a second demand shock. Paths share all eight axes.
    parts, demand = shock & 1, shock >> 1
    recovery = (14 - cart - crew) // 7
    backlog = strain = lost = 0
    fields = []
    for index, d in enumerate(days, 1):
        cost = parts * d["repairs"] * 6 if index <= 3 else 0
        delay = (cart * d["orders"] + crew * d["finished"] + wear * d["worn"] + cost) // 12
        backlog = mx.maximum(0, backlog + delay - recovery)
        lost = lost + d["closed"] + 12 * mx.minimum(8, backlog)
        thin = d["homes"] - d["cushion"]
        pressure = (pantry + (demand if index > 3 else 0)) * d["exposed"]
        pressure = pressure + earnings * thin + crew * d["waiting"]
        strain = mx.maximum(strain, pressure - relief * d["cushion"] - d["homes"])
        if index in HORIZONS:
            fields.extend([mx.sum(backlog == 0), mx.sum(strain > 0), mx.sum(lost)])
    return mx.stack(fields).tolist()


def scores(paths, seconds):
    validate(paths)
    # One budget for the entire batch. A slow run cannot give the later
    # alternatives a smaller or more favourable set of stresses.
    blocks = 4 if seconds >= 9 else 2 if seconds >= 6 else 1
    grid = mx.arange(BLOCK, dtype=mx.int32)
    axes = [(grid // 8**i) % 8 for i in range(6)]
    result = []
    for path in paths:
        total = [0] * 9
        for shock in range(blocks):
            fields = batch(path["days"], axes, shock)
            total = [a + b for a, b in zip(total, fields)]
        result.append([blocks * BLOCK] + total)
    return result


def comparison(paths, rows):
    text = ["Projected with one immediate trial, then ordinary rules. Each row gives day 3/7/14",
            "cumulative closed site half-hours, jobs finished, stressed household cases %,",
            "and post-shop shortfalls. Your last margin is coins minus food need, ? if unavailable.",
            "These matched stresses are sensitivities, never odds."]
    for path, row in zip(paths, rows):
        days = path["days"]
        values = []
        for j, n in enumerate(HORIZONS):
            closed = sum(d["closed"] for d in days[:n])
            done = sum(d["finished"] for d in days[:n])
            values.append(f'{closed}/{done}/{row[2+j*3]*100/row[0]:.0f}%/{days[n-1]["struggling"]}')
        text.append(f'{path["title"]}: {", ".join(values)}; '
                    f'margin {days[-1].get("ownMargin", "?")}, repeat payments {sum(d["repeated"] for d in days)}.')
    return "\n" + "\n".join(text)
