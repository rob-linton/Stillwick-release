# Stage 16 · A resident’s next intention

[Resident minds](Cognition.md) · [Decision menus](VillageDecision.swift) · [Local planner](../Language/infer.py) · [Rehearsal](../Tests/Stage16/ThoughtTests.swift)

A morning letter can give Taro a reason to help Jules later. If another opportunity arises, the planner can give a little extra weight to helping Jules. A plan reserves no appointment and transfers no food. Only the village can offer the next action and settle its effects.

## What the model sees

[ThoughtBrief](ThoughtBrief.swift) first reconstructs the menu from the frozen village. It resolves the [same opportunities](MindChoiceOptions.swift) as the resident planner, using permanent identities and today’s holders of the relevant jobs. [Named proposals](ThoughtActions.swift) cover visits to village projects, morning correspondence, social encounters, work or delivery at lunch and the host’s tea invitation. A separate evening visit stays with the CPU planner.

A menu with a single decision maker uses that [resident’s perspective](ThoughtContext.swift). It includes their temperament, values, emotions, active goal and progress. Household reserves appear when provision, spending or sharing is relevant. Personal estimates of success on a project or finding company at a site come from prior attempts. For named candidates the resident can recall their own family ties, liking, trust and estimate of need, with confidence. A morning forecast can flag a meeting they may miss. These estimates can be wrong.

When the proposals have different decision makers, the prompt contains only the time, question and public actions. A gift proposal names the giver and recipient without exposing the other household’s balance or prior debt. No private history, goals or reminders cross between viewpoints. Eligibility checks in the village still determine who appears on the menu.

## Memory and evidence

[ThoughtRecall](ThoughtRecall.swift) checks the deciding resident’s retained experiences for a matching person or site. A household shortage can also matter for a purchase, gift or provision. A prior visit to the same site can be relevant without naming a past companion. Future ticks are excluded.

The ranking combines strength, confidence, repetition, recency in watched days and relevance to the current purpose. A first pass covers distinct options. A second pass can add experiences for the same choice. Up to four distinct ticks enter the prompt. A tick is the half-hour settlement boundary, so several events can share it. Each option carries only the selected ticks that apply to it. A citation records which memories were available to the model. It cannot prove why the model chose an action.

## How a plan carries forward

A [record](ThoughtRecord.swift) retains the decision tick, participant IDs, named proposal, evidence ticks, follow-up purpose, model identifier and whether the primary choice changed. The action always comes from the shared menu vocabulary. Reminders are built from the purpose and eligible identities. Saved display text never enters the next prompt.

The newest record for the same resident in the village’s last 24 choices can influence a later half-hour for up to seven watched days. A Generations calendar jump does not consume this time. A successor at the same counter has a different ID. The earlier purpose must match an available action. A cool greeting cannot earn a friendship bonus.

| Match | Initial extra weight |
| --- | ---: |
| Same purpose and same named partner | 0.60 |
| Same purpose after a solo decision | 0.40 |
| Same purpose with a different partner or no current partner | 0.25 |

Divide the weight by one plus elapsed watched days divided by four. A new decision by that resident replaces the previous intention. A shared menu can give an option this weight privately without putting its actor’s history into the model prompt.

The current half-hour permits direct checks against the actor’s retained memories. Later, residents may leave and memories may fade. The save validator still checks permanent ID ranges, participant names, the action vocabulary for the decision hour, allowed models and bounded evidence dates. An old record cannot reconstruct an evicted memory or establish that the proposed action happened.

## Rehearsal

[ThoughtTests](../Tests/Stage16/ThoughtTests.swift) uses a temporary seed 71 village on two streets. It changes other residents’ private profiles, checks that shared prompts and unrelated viewpoints stay identical, injects an unrelated encounter, checks citation alignment, rejects malformed records and follows a plan through replacement and expiry. A 100-day Generations replay exercises all five menus and reloads the save. Synthetic choices in this test exercise the contract independently of model installation. Inference quality and model performance require the separate MLX checks.
