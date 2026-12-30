# The baker's spare loaf

The baker can spend the lunch hour at the counter or carry one loaf to the merchant, post carrier or fruit seller. At the first cart breakdown the carrier can miss a visit to the bakery. Watch for the baker to cross the street and put a loaf into the carrier's hands as the carpenter fits the axle pin.

## The decision

At 11:30 the morning's sales and cart movements have settled. The [plan](HelpPlan.swift) excludes a full pantry and requires three loaves on the shelf, leaving at least two for later customers. A household with an empty pantry takes priority over a discretionary visit. If exactly one eligible household has nothing to eat, the rules send the loaf there without calling the model.

The [local model](HelpRanker.swift) can compare two to four eligible actions. It receives features drawn from stock, the delayed cart, friendship and the baker's own recollections. The three kinds of recollection are a delivery received, help given and a missed promise. A memory from today or yesterday has full weight. An older memory has weight one divided by its age in watched days.

- The [existing worker](../Playback/TeaWorker.swift) gets one opportunity per decision window in a running session. The morning window opens at 11:30 and stops accepting submissions at 11:45. The evening comparison has its own window. Both use the same permission checks, cancellation, task and deadline. Only the companion owns a worker.
- A tie, insufficient time, disabled AI, input or pressure leaves the ordinary schedule in charge. The rules serve the first eligible empty household or leave the river walk and tea break in place. The model cannot spend a coin, remove stock or reopen a closed route.
- The owner rechecks the village, revision, day, memories and feasible options before recording a [choice](HelpChoice.swift). It shares a day and stable recipient code on existing numbered acknowledgements. The saver checks the code against its own options. A changed list cannot change which household a code names.
- At noon the booking replaces a walk for a visit or the tea break for work at the bakery. At most four market neighbours are active. One loaf moves into the reservation and stays visible on the shelf until 12:30. The [market](Market.swift) then serves one portion, the two people record the exchange and the [trade record](TradeBook.swift) associates the handover with any active repair. The actors and parcel use the existing animation clock. There is no new timer.
- The [journal](../App/JournalHelp.swift) retains the latest choice, whether it used the model, the provider version, whether the cart was delayed and the marks of relevant eyewitness accounts. A holder change clears an old decision involving a replaced shopkeeper. A cited memory was available to the model. Its presence alone does not establish its effect.

## Reproduce the model

Run `python3 -B Mac/Tools/HelpTraining/train.py --check` to compare the [fitted coefficients](HelpWeights.swift) with the saved table. Omit `--check` only when intentionally replacing the model. A new version also needs a compatibility decision for existing records. Training here used CPython 3.8.3 and NumPy 1.24.4. Playback has no Python dependency.

[Training](../Tools/HelpTraining/train.py) creates 16,384 synthetic pairs with seed 10621. Both actions in each pair share the same shelf, flour and cart conditions. Authored preferences reward a returned kindness and help during delays. A recent repeat, a failed promise or low supplies can favour staying. Logistic noise creates binary teaching labels. Ten Newton steps fit a regularised logistic regression to the difference between action features. No real village data or human preference judgements are used.

The compiled model `lunch-v1-1487c270ee7c3984` has nine coefficients occupying 72 bytes before container overhead. It scores each action relative to staying at the counter and returns the unique highest label. The inputs omit role names and option position. Every essential claim and all exchange quantities are checked by the rules independently of the score.

## Evidence on one M3 Pro

Run `bash Mac/test.sh` after building. The [worker and stock tests](../Tests/Stage10/HelpTests.swift) use isolated villages. The [native scene check](../Tests/Stage10/ProvisionVisual.swift) uses the same drawings as the two hosts.

| Check | Observed result |
| --- | --- |
| [One memory removed](../Tests/Stage10/HelpMemory.swift), seed 71 | After a rules-only first day, the baker remembers a letter brought at 15:30. With that one account, mark 273601, the baker takes lunch to the post carrier on day two. Removing only that account leaves the baker at the counter. The carrier receives one fewer portion and the shop keeps one extra loaf. |
| Paired noons | Across seeds 1–8 and 24 watched dates per seed in Generations, 98 accepted decisions included 18 with a delayed cart. The baker stayed 56 times. The recipient differed from the ordinary schedule in 35 of the 192 comparisons. The other 94 noons used rules alone, including 29 deliveries. Reversing option order retained every accepted winner. The test advances the chosen history after each comparison. |
| [Two processes](../Tests/Stage10/HelpRelay.swift) | A private companion and saver agreed on the carrier. After dismissal the SQLite checkpoint and projected scene matched through delivery. A duplicate save added no second loaf or repair entry. |
| Staging | A check of three eligible recipients across seven display sets verified a shared pitch clear of the family's stopping marks. In each of three single-street scenes the carrier's and baker's hands met the same loaf. Pausing retained its position and cleared the animation, then the parcel left the scene. |

The optimised help test executable accepts `--benchmark`. It prints the first ranking and 100 further rankings in nanoseconds. On macOS 27.3.1 (26C91), 20 separate processes measured median, p95 and maximum first rankings of 5.88, 10.63 and 11.63 microseconds. The 2,000 subsequent calls measured 0.167, 0.334 and 37.625 microseconds. These are elapsed times for scoring three options only. They exclude process launch, planning, task scheduling, permissions, storage and drawing. Development work was running concurrently. These checks leave preference studies, full energy measurements and baseline Air and Mac mini trials open.
