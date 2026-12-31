"""One resident's project stress grid on the existing local MLX GPU queue.

Eight levels each of turnout, funding, supply and craft availability,
four possible demands on savings and four competing demands on work time.
These deliberately broad tests are neither learned probabilities nor votes.
"""
import mlx.core as mx

COUNT = 8**4 * 4**2


def scores(facts, count):
    def checked(item, key, high, low=0):
        value = item[key]
        if type(value) is not int or not low <= value <= high:
            raise ValueError(key)
        return value

    actions = facts["actions"]
    if not 2 <= count <= 9 or len(actions) != count:
        raise ValueError("actions")
    trust = checked(facts, "coordination", 100)
    cash = checked(facts, "cushion", 8)
    competition = checked(facts, "competition", 3)

    def col(key, high=1, low=0):
        return mx.array([checked(row, key, high, low) for row in actions])[:, None]

    grid = mx.arange(COUNT)
    # At low turnout a supporter leaves. At high turnout two others
    # may join. Keep objections intact throughout this sensitivity test.
    turnout = grid % 8
    votes = col("supporters", 64) + turnout // 2 - 1
    quorum = (votes >= 3) & (votes > col("objections", 64))

    # A later order gains a recruitment window but risks losing a
    # worker to an intervening shift. Score a request conditional on assent.
    later = col("later")
    def available(pledges, dimension):
        # A missing contribution may be recruited, a promised one can
        # still fall through. Negative indicates an inapplicable cost.
        threshold = 2 + trust // 25 - competition + 3 * pledges
        threshold = threshold + (-later if dimension == 512 else later)
        return (pledges < 0) | ((grid // dimension) % 8 < threshold)

    team = (available(col("funds", 3, -1), 8) & available(col("supplies", 3), 64)
            & available(col("workers", 3), 512))
    stretched = (((col("personalCost") == 1) & (grid // 4096 % 4 + 1 > cash + later))
                 | ((col("personalShift") == 1) & (grid // 16384 + competition >= 3)))
    ready = (col("open") == 1) & quorum & team & ~stretched
    totals = mx.stack([mx.sum(ready, axis=1), mx.sum(stretched, axis=1)], axis=1)
    return totals.tolist()


def comparison(facts, order, letters):
    values = scores(facts, len(order))
    rows = [f"{letter} {values[i][0]}/{values[i][1]}" for letter, i in zip(letters, order)]
    timing = (" Assume agreement to a requested delay, one extra coin of headroom, easier recruitment "
              "of funds and fewer free workers. An unanswered request lapses."
              if any(row["later"] for row in facts["actions"]) else "")
    return ("\nMatched stress tests out of 65536, project viable / your pledge under strain. "
            "Tests of turnout, missing contributions, time and money, not odds. "
            + ", ".join(rows) + ". You may decline even a viable plan." + timing)
