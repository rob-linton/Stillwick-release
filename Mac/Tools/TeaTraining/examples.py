"""Synthetic teaching pairs. All memories refer to an encounter the host witnessed."""

import numpy as np


def history(rng, hosts):
    """One possible guest per host. No save file or real user information is used."""
    n = len(hosts)
    days_known = rng.integers(1, 13, n)
    familiarity = days_known / 12
    affection = np.clip(familiarity + rng.normal(0, 0.23, n), 0, 1)
    trust = np.clip(affection + rng.normal(0, 0.27, n), 0, 1)

    def remembered(chance):
        return rng.uniform(0.1, 1, n) * (rng.random(n) < chance)

    gratitude = remembered(0.35)
    hardship = remembered(0.25)
    mentorship = remembered(0.25)
    rivalry = remembered(0.20)
    attraction = remembered(0.25)
    last_meeting = rng.integers(0, 15, n)
    previous_tea = rng.integers(1, 10, n)
    previous_tea[rng.random(n) < 0.5] = 100
    last_meeting = np.minimum(last_meeting, previous_tea)
    today = rng.random(n) < 0.2
    last_meeting[today] = 0
    met_today = last_meeting == 0
    recent_tea = np.maximum(0, 1 - (previous_tea - 1) / 6)
    absence = np.minimum(1, last_meeting / 12)
    return np.column_stack((affection, trust, familiarity, gratitude, hardship,
                            mentorship, rivalry, attraction, met_today, recent_tea,
                            absence, hosts))


def preference(history):
    """Authored priorities for imitation. They are not human ratings."""
    (affection, trust, familiar, thanks, hardship, lessons, rivalry, attraction,
     today, tea, absence, outgoing, generous, curious) = history.T
    friendship = (1.15 - 0.5*outgoing)*affection + 0.7*trust + (0.7 - 0.45*outgoing)*familiar
    care = (1.5 + 0.55*trust)*thanks + (0.9 + 1.75*generous + 0.25*trust)*hardship
    teaching = (0.85 + 1.25*curious + 0.2*trust)*lessons
    company = (0.35 + 0.9*outgoing + 0.3*curious)*absence
    repeat = (1.15 - 0.55*outgoing)*today + (1.5 + outgoing)*tea
    return friendship + care + teaching + company + 0.35*attraction - 1.95*rivalry - repeat


def examples(rng, count):
    hosts = rng.random((count, 3))
    left, right = history(rng, hosts), history(rng, hosts)
    # A soft target expresses the strength of the preference. Both guests
    # share one host and use the same network. A tie gives a target of 0.5.
    target = 1 / (1 + np.exp(preference(right) - preference(left)))
    return left - 0.5, right - 0.5, target
