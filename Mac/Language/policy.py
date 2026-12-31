"""Matched three-day sensitivities for public rules, on the owner's MLX queue.

Each input is an aggregate of a separate Swift rollout. Apply the same six
eight-level stresses to each path. Keep arithmetic integral for replay.
"""
import mlx.core as mx

COUNT = 8 ** 6
LIMITS = dict(closed=384, exposed=64, waiting=10, orders=3, finished=10,
              worn=8, cushion=64, homes=64)


def validate(paths):
    if not isinstance(paths, list) or not 2 <= len(paths) <= 11:
        raise ValueError("policy count")
    names = set()
    for path in paths:
        name = path["title"]
        if (not isinstance(name, str) or not name.isprintable() or not 1 <= len(name) <= 48
                or name in names or len(path["days"]) != 3):
            raise ValueError("policy path")
        names.add(name)
        for day in path["days"]:
            for field, limit in LIMITS.items():
                if type(day[field]) is not int or not 0 <= day[field] <= limit:
                    raise ValueError(field)
            if max(day["cushion"], day["exposed"]) > day["homes"]:
                raise ValueError("household count")


def scores(paths):
    validate(paths)
    # One path at a time keeps scratch space independent of menu size.
    grid = mx.arange(COUNT, dtype=mx.int32)
    cart, crew, wear, pantry, earnings, relief = [(grid // 8**i) % 8 for i in range(6)]
    results = []
    for path in paths:
        backlog = strain = lost = 0
        for day in path["days"]:
            # Carry delayed jobs into the next day. Extra cart capacity
            # cannot compensate for an absent worker. No double counting
            # the original queue as a fresh disruption at each step.
            delayed = (cart * day["orders"] + crew * day["finished"] + wear * day["worn"]) // 12
            recovery = (14 - cart - crew) // 7
            backlog = mx.maximum(0, backlog + delayed - recovery)
            lost = lost + day["closed"] + 12 * mx.minimum(8, backlog)
            # Aggregate vulnerability to food demand and lost wages.
            # The stresses are shared, not draws from personal accounts.
            thin = day["homes"] - day["cushion"]
            pressure = pantry * day["exposed"] + earnings * thin + crew * day["waiting"]
            reserve = relief * day["cushion"] + day["homes"]
            strain = mx.maximum(strain, pressure - reserve)
        results.append(mx.stack([mx.sum(backlog == 0), mx.sum(strain > 0),
                                 mx.sum(lost)]).tolist())
    return results


def comparison(paths, totals):
    lines = []
    for path, (clear, pressure, lost) in zip(paths, totals):
        days = path["days"]
        closed = sum(d["closed"] for d in days)
        finished = sum(d["finished"] for d in days)
        lines.append(f'{path["title"]}: {finished} finished, {closed} closed, '
                     f'{clear} recovered, {pressure} strained, {lost / COUNT:.1f} stressed.')
    return ("\nConditional three-day projections if adopted now. First row keeps current terms. "
            "Finished jobs and closed site half-hours come from the village simulation. "
            "Of 262144 matched stresses, recovered counts cases with no extra backlog by day three, "
            "strained counts household pressure. Stressed is mean closed site half-hours under disruption. "
            "These are sensitivities, not probabilities or guarantees.\n" + "\n".join(lines))
