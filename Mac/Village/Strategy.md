# Stage 15 · A resident's choices across four seasons

How much does yesterday's kindness change a decision today? How much does the possibility of a difficult winter affect the same choice? The [forecast](VillageForecast.swift) compares the same legal actions in the same possible futures, then adds a personal assessment to each action's trained preference. Each assessment uses the resident's actual evidence at the decision tick. It runs once per action outside the loop that simulates later days.

## Who decides

[Opportunity construction](MindChoiceOptions.swift) maps each menu slot to the living person who would take the action. The visitor considers a familiar place. The morning plan belongs to its author. The first person in a social proposal initiates the encounter. The baker decides whether to work at the counter or make an eligible delivery. The tea keeper chooses a guest. A later evening caller has a separate assessment even when the two labels share a message. A new holder of a trade consults their own memories. A resident may choose the library hoping to learn. A visit without a lesson earns no skill progress, although meeting someone there can count toward a friendship.

## What the resident knows

[Personal assessment](MindChoice.swift) uses a directional estimate of cooperation and need. Confidence determines how much an observation changes the estimate. A large prediction error reduces confidence for the next decision. A stranger starts with even odds of cooperation and a one-in-four estimate of need. Meeting someone can make their behaviour easier to predict without implying they are short of provisions.

Two older linear models take another household's need as a feature when comparing care visits and gifts. The planner subtracts those terms and replaces them with the acting resident's estimated need using the same coefficients. Even a very confident belief can be wrong. The household making a gift knows its own pantry. Eligibility, the original classifier's abstention on ties, and the village-wide consequences in the detailed simulation continue to use authoritative state. The experiment isolates the personal part of the decision. It does not model a wholly hidden world.

[Motives and recall](MindChoiceMotives.swift) combine each person's current priorities and feelings with evidence tied to that partner or place. A remembered lesson can favour returning to that teacher. A rival's reliability as a partner and an opportunity to confront a rival can carry opposite signs. A reminder from the [overnight forecast](SocialOutlook.swift) applies only to the resident whose contact is at risk. A forecast changes a preference, never a promise or a balance.

## How far ahead

[MindStrategy](MindStrategy.swift) solves a finite-horizon decision problem by backward induction. The resident can pursue a goal or leave time to rebuild reserves. A four-season horizon covers today's opportunity and three subsequent seasons. Each season has five milestones from 0 to 100 per cent and two possible states of the household cushion. Intermediate progress and uncertainty about reserves use interpolation. Completion gets full value. At the horizon, unfinished work earns half its fractional value. Future seasons have a discount factor of 0.9.

Each action compares the expected value of pursuing the goal now with the expected value of deferring it. Later decisions take the better of those actions in each possible state. The model charges for using a scarce portion or committing money to a project, weights the risk by personal caution and gives winter a higher shortfall risk than autumn. Confidence in a partner affects the likelihood of progress. Switching goals can forgo a valuable opportunity to advance a partly finished commitment.

These are experimental priors. The four seasonal opportunities are an abstraction, separate from the detailed simulation of shops, households and appointments. They add no watched days, supplies, meetings or path counts to the meter. Only real settlements can update progress or change a resident's knowledge.

## Paired check

The [strategy test](../Tests/Stage15/StrategyTests.swift) starts with seed 71, all three streets and Generations. It follows the ordinary schedule for 30 watched days. For each menu with a unique primary rank, it computes a single complete round of detailed consequences. It gives exactly those scores to both policies, first without and then with the personal assessment. Neither recommendation changes the next menu. Two further comparisons remove the seasonal advantage or the experience term individually. These effects can overlap.

The same suite checks the effect of meeting a helpful neighbour or rival, a surprise that weakens confidence, an unrelated private belief, a competing expense in winter, a completed goal and a saved assessment replay. Use the counts to assess sensitivity. Estimating long-run welfare or how clearly viewers recognise someone's intentions requires additional experiments.

## Local observations

On the M3 Pro on 31 December 2026 the optimised paired check changed **34 of 140** recommendations. Removing only the four-season advantage from the full policy changed five winners. Removing only the contribution from memories, practice and social expectations changed fourteen. The ordinary schedule supplied no nightly planning reminders in this experiment.

| Decision | Changed | Compared |
| --- | ---: | ---: |
| Morning destination | 1 | 8 |
| Morning ambition | 6 | 21 |
| Neighbour at 09:30 | 8 | 27 |
| Noon allocation | 2 | 15 |
| Neighbour at 14:30 | 8 | 29 |
| Neighbour at 17:30 | 5 | 11 |
| Tea and evening call | 4 | 29 |

Across the 67 neighbour proposals, both policies selected seven distinct kinds of encounters. Gifts fell from 28 to 18, repayments rose from 21 to 26, flowers rose from four to ten and outings with a child fell from eight to seven. Rivalry, tea and walks each occurred twice under both policies. These are recommendations on a fixed history. They are separate from the encounters that actually took place in that replay.
