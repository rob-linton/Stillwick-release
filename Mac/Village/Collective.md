# Stage 20 · Organising public work

[Places](Places.md) · [Family funds](Households.md) · [Negotiation](Negotiation.md) · [Journal](../App/Journal.md) · [Rebuild](../../REBUILD.md)

Follow the teacher’s proposal for a lending shelf. Another resident might offer a coin for materials. A third might support a flower garden instead. Look for an inspection, the order, three separate shifts and eventually a visitor. The dates of a decision, a payment and a finished building can be days apart.

## Who can ask

The [needs assessment](CollectiveNeeds.swift) reads actual gaps in the eight kinds of landmark, visible addresses, keepers, professions, children, deaths and wear. An adult can propose a project in their own trade or a repair at a site they look after. A proposed memorial remembers the deceased person who prompted it even if the family register moves on before the order. A new address favours less crowded streets, allowing for other proposals. At most three active plans on visible streets can occupy those openings at once. If a street disappears, a paid job waits at its own address. Other streets can still start proposals.

The first riverside bench retains the original introductory order. Format 14 adds an empty [collective ledger](CollectiveLedger.swift) on upgrade. Earlier paid kits and existing mail deliveries keep their terms. An old unfunded foundation can attract a proposal at its original address. A separate parcel arriving before a purchase closes the campaign without charging donors. The controlled Stage 19 policy uses the previous automatic funding rules from a fresh start.

## Decisions and disagreement

[Menus](CollectiveMenu.swift) expose only actions possible for that speaker. The organiser starts with a vote in favour. A neighbour can object, back the work, volunteer in their own trade, underwrite the cost of the work or order materials. Backing a project by itself costs nothing. Pledges imply support. An opponent can change their mind. Withdrawing removes their pledge and support. The organiser can close the whole proposal before payment, outside the inspection itself.

One material or funding donor can ask for a day's delay. This stops the purchase. The organiser has an independent choice. Agreeing pushes the earliest purchase to the day after the later of today and the original first eligible day. Declining releases that pledge. An answer must be made within one watched day. The original receipt tick sets the deadline, including for a delayed display. The next hourly check releases an expired pledge. Another donor can step forward. A simple wait on a menu has no such binding effect.

The [language worker](CivicReasoning.swift) can assess these questions on the same queue as personal arrangements. An applied selection spends one public turn for that half hour. The owner and projection reconstruct the project, its revision, speaker and full menu. Between 07:00 and 17:59 an [authored decision](CollectiveVotes.swift) can take place at half past if no public decision arrived in the preceding half hour. The fallback uses the speaker’s learned ratings, trust, rival commitments and the organiser's recent record. It does not require a model. The journal preserves the source and the tally at the time. Later consequences distinguish a project influenced by a model choice from a decision authored by the model itself.

## How the order reaches the street

- [Site meetings](CollectiveWork.swift) need two or three actual participants. Leave time for a third by waiting for up to six village hours before accepting a pair. Preserve bookings, lessons, ceremonies, stories and skilled repairs. As for existing building work, an unspent postal assignment can yield during selected openings. Require the inspection to precede sunset. Record it at half past. A dissenting participant remains a dissenter in that performance even if they change their vote later.
- [Funding](CollectiveFunding.swift) needs a majority of votes cast, at least three supporters, the inspection, a volunteer and all required contributions. A repair costs one coin for a kit. New work adds a second coin from another household. Pledges identify the consenting household. A move releases the pledge before ordering. Payments return to the existing co-operative fund. Workers volunteer their time and receive no special wage. Materials represent the existing kit allowance for the work, independent of reserved market stock.
- Keep the next meals and two additional coins in each purse. Exclude households with outstanding postal goals. At order time recheck the residents, household membership, competing demands, the cart and the visible site. Opening a proposal makes no debit. A repair can be discussed at the first sign of wear and purchased only when the existing threshold of two marks is reached.
- From the next watched day, up to one collective order can win the cart each day. Rank eligible bids by four points per net vote, two per day of waiting, nine for a closed site and the organiser's recent standing. Resolve ties in opening order. Explain a losing bid in the project history. An unfunded campaign closes after six watched days or when the organiser leaves.
- [Work bookings](PlaceSchedule.swift) require the consenting tradesperson to be available. A change of trade ends that commitment. A successor can independently volunteer for a previously paid job. The ordinary [settlement](PlaceCare.swift) consumes one unit per shift. Three watched dates produce a new landmark. One repair restores the existing site. A supporter who is still present gains up to three points of confidence in each distinct organiser and worker's reliability and up to two in trust. Nobody acquires an opinion about themselves.

The ledger keeps ten projects, retaining active ones, plus 48 recent events. The main facts about an active project outlive individual entries. A leader's standing is twice their completed projects less their closed failures among the retained projects, clamped to −10…10. It includes closures for outside circumstances, so it cannot be interpreted as a judgement of personal fault. No individual refusal incurs a relationship penalty. These thresholds, costs, priorities and weights are prototype choices.

## Reproduce the simulation checks

On Apple silicon, use the [project toolchain](../../REBUILD.md) and run from the root. This checks simulation only, on generated villages. No installation, personal database, MLX model or network access is needed. The vote and negotiation fixtures substitute typed choices for inference.

```sh
(
  set -eu
  scratch=$(mktemp -d)
  trap 'rm -rf "$scratch"' EXIT
  xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -whole-module-optimization Mac/Shared/StreetPanel.swift \
    Mac/Routes/StreetTimes.swift Mac/Village/*.swift Mac/Village/Generations/*.swift \
    Mac/Tests/Stage20/CollectiveTests.swift -o "$scratch/collective"
  "$scratch/collective" --long
)
```

The [tests](../Tests/Stage20/CollectiveTests.swift) compare daily steps with half-hour steps and periodic JSON reloads, including varying street layouts and both sides of real charges. They also rerun each order with a depleted payer, check independent votes, delayed terms, refusal and withdrawal, and reject invalid states. The runs below exercise the authored policy in Generations. They do not measure language quality or real-world behaviour.

### 31 December 2026 · M3 Pro

| Seed | Watched days | Layout | Proposed | Inspected | Orders | Shifts | New sites | Repairs | Closed unfunded | Largest sampled save |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 71 | 36 | All streets | 26 | 24 | 23 | 35 | 6 | 17 | 0 | 80,661 bytes |
| 142 | 500 | Rotating daily | 439 | 403 | 318 | 332 | 7 | 311 | 118 | 99,424 bytes |

Both runs held inspections on all three streets. Seed 142 finished all seven additions to the original bench. At the cutoff three proposals were still open in each village. Counts of inspections include proposals which did not subsequently win an order. Save sizes are sampled JSON byte counts. They exclude the database, drawings and model. Neither run establishes an energy target or a typical rate of agreement.
