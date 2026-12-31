# Stage 19 · How experience changes a person

Two people can start equally generous and make different offers later. One has received help several times. The other has lived through lean mornings. The [counterfactual test](../Tests/Stage19/LearningTests.swift) takes two copies of the same resident, changes only those experiences and asks how each would rate the same opportunity to share.

## What changes

A birth ID still determines the [original six ratings](MindResident.swift). [Personality development](PersonalityDevelopment.swift) keeps a separate signed total of evidence for each. Six units of evidence move a rating by one point. Fractions round towards the original rating. Opposing evidence can reverse progress. No trait can move more than 20 points from its starting value or leave 0–100. These are simulation parameters for testing.

| Observed experience | Rating | Units |
| --- | --- | ---: |
| Received help | Generosity | +3 |
| Gave help | Generosity and ambition | +1 and +3 |
| Fulfilled a support goal | Ambition | +3 |
| A disappointing exchange, a failed postal plan or a broken arrangement | Caution | +3 |
| A household still short after shopping | Caution | +2, or +4 while growing up |
| At least one spare portion and one coin per household member after shopping | Caution | −1, or −2 while growing up |
| Shared a lesson or fulfilled a learning goal | Curiosity | +2, or +6 while growing up |
| Lost someone close | Sociability | +6 for starting sociability of at least 50, otherwise −6 |
| Kept an arrangement | Loyalty | +2 |
| Accepted an apology, for both participants | Loyalty | +6 |

[LearningLedger](LearningLedger.swift) reads the resident's own new memories and settled agreements once per watched half hour. A paid delivery can count as a kept appointment. It gives neither side a generosity reward. When someone substitutes for a supplier, the people who actually met receive credit. An offer, a refusal, a delay or a forecast cannot earn credit for a meeting. Accepting an apology changes the relationship while leaving the earlier broken appointment in the record.

Childhood weights apply to children and adolescents. Infants receive no adjustments. At midnight the ledger removes profiles that have left the register. A new baker can inherit a counter while starting with a fresh profile. The last 64 whole-point changes remain as dated [events](LearningEvent.swift) with permanent IDs. Older saves start collecting evidence from the next settlement. Suspended time, unseen calendar years and simulated futures add nothing.

## How a later choice uses the change

[Personal values](PersonalValues.swift) combine current ratings with existing nightly priorities. Independence balances self-direction and appetite for company. Security combines caution with the household priority. Fairness combines generosity with concern for the community. Belonging combines sociability with friendship. Tradition draws on family and loyalty. Ambition and curiosity use their adjusted ratings directly.

[MindChoice](MindChoice.swift) adds a preference between −1 and +1 to each available action. Security matters more when the action costs a portion or coins. Belonging favours company, curiosity favours learning and tradition adds weight to familiar places. The [private appointment brief](ThoughtContext.swift) and [resident reflection](ResidentContext.swift) use the same current values. A shared public menu has no private profile. The model can choose a listed action. It cannot write a trait, set a price, spend a reserve or assign another person's consent.

[Social inference](SocialInference.swift) estimates affinity, caution, reliability and willingness to repair a relationship from the observer's directed history. With no recorded tie each estimate starts at 50. Seven watched days without a recorded update halve the distance from neutral. This leaves the original observations intact. Initiatives, supplier selection and future appointments use those estimates. A wish to reconcile can coexist with low reliability. The next agreement still needs to be kept.

All adjustments use bounded integer data in the existing owner transaction. They add no polling, inference worker, render loop or wall clock. The [controlled studies](../Tests/Research.md) separate the effect of values on one menu from the longer effects of different encounters, negotiation and model availability.

## Check a fresh checkout

Run `bash Mac/Tests/Stage19/check.sh` with the optional model and GPU flags unset. The learning checks use synthetic residents, test both sides of an accepted apology, reject a malformed profile and repeat 30 watched days with daily saves and reloads. The separate [research launcher](../Research/run.sh) reports how often a later menu changes when current values or learned traits are held out.
