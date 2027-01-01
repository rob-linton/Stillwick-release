# Stage 23 · Local language inference

Stillwick can use one local language model for [resident reflections](../Village/Reflection.md), appointments and follow-up intentions. It also runs a [Metal comparison of the available actions](../Village/MetalStrategy.md). The existing [forecast](../Village/Foresight.md) still estimates the consequences of each choice. No extra display starts another planner.

## Comparing a proposed rule

[Council choices](../Village/CouncilAgenda.swift) share the serial owner queue with projects and social choices. On external power the [scheduler](../Village/CognitionScheduler.swift) admits a real resident question first. A representative can offer several policies. A voter sees the actual motion, public facts and alternatives, including waiting. A resident has one position on that ballot and can reconsider it once after someone expresses a contrary view. A later speaker sees the [public argument](../Village/PolicyArgument.swift) and their own impression of the speaker. No one receives another resident’s private model draft.

## Reviewing a decision on external power

A research council question uses [one local session](infer.py). The [resident, analyst, critic, historian, forecaster and reviewer](review.py) are successive private cues to the same model. They share a key/value cache and one deadline. The resident may vote, request more evidence, decline or wait as the menu permits. An [investigator](../Village/Inquiries.md) may request another witness once. A later opportunity uses the updated evidence and a fresh cache. Only public actions, aggregate evidence and personal outcomes carry forward. The model weights stay fixed.

[PolicyStudy](../Village/PolicyStudy.swift) keeps the legal menu unchanged. An investigation can compare up to eight distinct paths, led by the current practice and the specific remedy. It runs the rule for two or three days then restores ordinary rules through day 30, without inventing new votes. Each path uses the same origin, clock and visible streets. The worker receives aggregates and the speaker's own household margin. A request is under 98,304 bytes before the newline. Replies are capped at 2,048 bytes each. A research prompt may use up to 2,048 tokens. An eligible request gets at most 12.5 seconds including the Swift copies. The private draft adapts to throughput with a maximum of 124 tokens by day or 128 at night. A shorter window can skip later cues. The decision is restricted to the shuffled menu.

[The MLX Metal kernel](research_grid.py) evaluates a matched grid of cart delay, labour shortage, wear, extra food demand, lost earnings and relief. Each axis has eight levels. The time remaining after the serial Swift rollouts determines the additional binary disruptions.

| Time available | Disruptions added to the six axes | Cases per path |
|---|---|---:|
| Under 5 seconds | None | 262,144 |
| 5 to under 7 seconds | Repair parts during days 1–3 and extra demand from day 4 | 1,048,576 |
| 7 to under 9 seconds | Also fewer workers from day 8 | 2,097,152 |
| 9 seconds or more | Also delayed relief from day 15 | 4,194,304 |

The largest comparison covers 33,554,432 path-cases. It observes the same cases at days 3, 7, 14 and 30. The GPU counts an empty backlog, any household strain and cumulative closed site half-hours. The prompt shows the unshocked closures and jobs, share of cases with strain, final shortages, wealth gap, unfinished projects, own margin and signed historical adjustment. Artificial disruptions have no measured probability. Each thread handles eight cart levels. Each reduction covers 16,384 threads and stays below signed 32-bit capacity. Python combines partial totals with wider arithmetic. [Reproduce the integer comparison](../Tests/Review.md) independently of inference.

The worker reports live cue changes to the [meter](../Saver/Feed.md) using the existing progress channel. A brief phase can pass between samples. Stress counts refer to the last completed comparison. Nothing runs per display. The existing power, memory, thermal, load and idle checks still apply.

## Stage 22 comparison of an amendment

[The study](../Village/PolicyStudy.swift) takes value copies of the same village, household balances, clock and street layout. It tests current practice, new proposals, any offered change and the ordinary queue, deduplicating by rule and condition. Policy rollouts start immediately for two or three days, followed by ordinary rules to day fourteen. There are no speculative elections or repeat adoptions. Public projects and costs continue. Rollouts run serially under the request deadline with cancellation checks at each half-hour. The policy paths can tie.

The companion sends daily aggregates and the deciding resident’s own household margin to [policy_stress.py](policy_stress.py). A margin is coins minus meal shortfall. The job transmits no list of other families' finances. The historical comparison retains the 1,536-token prompt ceiling and the same installed weights.

The Metal grid shares six eight-level axes across every alternative. They represent cart delay, crew absence, wear, food demand, lost earnings and relief. Each block covers 262,144 combinations. With at least six seconds after the rollouts, add temporary parts shortages. With nine seconds or more, include the interaction with extra food demand after day three. The largest grid covers 1,048,576 combinations per path and five paths at most. Each combination gives three cumulative readings in the same pass. The displayed count includes a combination once per path.

The model receives predicted cumulative site closures and finished jobs, stress share, the latest post-shop shortfalls, repeat payments and personal margin. It can consider the objection, a workable alternative and what evidence might change its view. Counts under artificial stresses are sensitivity measurements. They have no calibrated probability interpretation. See the [independent integer enumeration](../Tests/Stage22/stress_test.py) and the [observed trial](../Tests/Deliberation.md).

The historical [Stage 21 worker](policy.py) still handles a three-day study with the original six axes. The [old test](../Tests/Stage21/policy_test.py) exercises that path.

The worker shuffles the allowed action letters and chooses one action and one personal intention. When voting on policy with historical evidence, a separate constrained selection can identify which public concern to raise. Swift renders the selected facts from the ledger. This increases the variety of evidence without treating model prose as a vote. No private analysis is returned. Council grants, assignments and votes are never parsed from text. [Evidence](../Village/PolicyEvidence.swift) is advisory. [The journal](../App/Community.md) shows choices and outcomes.

The [task label](../Village/CognitionTaskTitle.swift) follows the request from the first forecast until inference ends. It can change faster than the UI samples. Measured request occupancy includes the serial rollouts, comparison and model pass. The worker’s milliseconds cover prompt and inference work including its Metal comparison, excluding Swift rollouts. Decode speed excludes prefill. MLX allocation, elapsed time and the existing GPU samples are different measurements. No extra model, timer, listener or GPU measurement loop is started. See [reproduction and results](../Tests/Governance.md).

## Considering public work

[Stage 20](../Tests/Organisation.md) reuses one warm model. It reads the resident’s own aims, recent lessons and household situation, the public proposal, shortages and competing projects. The [brief](../Village/CivicReasoning.swift) distinguishes a pledge from a purchase. The model returns a legal action index and a following aim. The public account comes from the actual recorded terms. Civic replies carry no free-form speech or model draft.

For each action, [Swift](../Village/CivicForecast.swift) predicts the public tally and commitments if that resident took it. [MLX](civic.py) applies 65,536 matched conditions to each action, on Metal, inside the existing time limit. The grid uses eight turnout values, eight levels each of funding, supply and labour availability and four levels each of additional expense and time pressure. Turnout can lose one supporter or add up to two. Existing objections persist unless the speaker changes position. An order for a repair requires no second funder.

For each resource, an eight-level shock passes when below two plus the speaker’s coordination rating divided by 25 (rounded down), plus three per pledge and minus the number of competing projects (capped at three). The coordination rating combines estimated reliability with three times the organiser’s standing. A delay assumes assent, one extra step of headroom for funding, materials and savings, and one fewer step for labour. For an organiser leaving a timing question unanswered, the comparison models expiry of the pledge. It counts scenarios where the plan clears these constraints and scenarios where this person's own pledge would be stretched. **These are sensitivity counts.** They have no empirical calibration. Legal options come from the village and the simulation checks actual consent, inspection, timing, stock and protected balances independently.

The worker shuffles the menu, keeps each pair of counts with its letter and reserves time for both constrained selections. On a busy GPU it shortens the draft. Cancelling, losing power or missing the slot discards the reply. The existing power, motion, thermal, memory, idle and load gates still apply. With inference unavailable, the [authored fallback](../Village/CollectiveVotes.swift) can speak on an unused turn.

## Rebuild the local model from a clean Mac

The app and saver build and run without a Python installation or language weights. The optional MLX worker needs **Apple silicon and macOS 15 or newer**. Quit the companion before provisioning or changing a runtime. Work as the intended user, from the repository root. The commands below use macOS tools including Bash, curl, tar and shasum. They need no administrator access, Homebrew, system Python, preinstalled uv, Hugging Face login or API key.

Choose one size. The first install needs internet access unless you have an [offline kit](#save-an-offline-kit). The memory thresholds are Stillwick’s prototype admission rules. The sizes below are for model files alone. Allow about another 0.6 GiB for the runtime, cached installers and working space. Keep extra space for any backup.

| Model and exact published revision | Minimum unified memory | Model files | Online setup |
| --- | ---: | ---: | --- |
| [Qwen3 8B, 4-bit](https://huggingface.co/mlx-community/Qwen3-8B-4bit/tree/545dc4251c05440727734bcd94334791f6ab0192) | 16 GiB | 4.3 GiB | `bash Mac/Language/setup.sh 8` |
| [Qwen3 14B, 4-bit](https://huggingface.co/mlx-community/Qwen3-14B-4bit/tree/a4d9b2df59d2c150bef02fcbe0d91046b7ca33a4) | 32 GiB | 7.8 GiB | `bash Mac/Language/setup.sh 14` |

A Mac with enough memory can run both setup commands, one after the other. Both sizes share a runtime. The companion loads one model at a time. Lower-memory Macs retain the simulation and supported Metal paths. Neither the build nor playback invokes setup.

### What Git supplies and what must survive elsewhere

Git contains the helper, the decision protocol, the setup programs and the exact artefact manifest. A clean install obtains the following published inputs. Keep a trusted checkout of the same commit with the kit so the hash expectations survive independently of the copies.

| Input | Provenance and use |
| --- | --- |
| Native installer | [Astral uv 0.8.3](https://github.com/astral-sh/uv/releases/tag/0.8.3), `uv-aarch64-apple-darwin.tar.gz`. Its [release checksum](https://github.com/astral-sh/uv/releases/download/0.8.3/uv-aarch64-apple-darwin.tar.gz.sha256) is pinned in [runtime.sh](runtime.sh). Only the temporary uv executable runs. |
| Interpreter | [Astral’s CPython distribution](https://docs.astral.sh/uv/guides/install-python/) for native ARM, CPython 3.12.11 build 20250723. The exact `aarch64-apple-darwin-install_only_stripped` archive and SHA-256 are taken from [the matching uv release manifest](https://github.com/astral-sh/uv/blob/0.8.3/crates/uv-python/download-metadata.json). |
| Python packages | [requirements.txt](requirements.txt) pairs each PyPI wheel URL with its exact version and SHA-256. The 40 wheels include MLX and MLX Metal 0.29.3, MLX-LM 0.29.1, Transformers 5.27.1, Tokenizers 0.23.3 and NumPy 2.6.0. The lock targets CPython 3.12 on Apple silicon. |
| Trained model | [Models.json](Models.json) pins the repository, commit, filenames and SHA-256 values. The 8B edition uses one safetensors shard and the 14B edition uses two. Each also needs its index, configuration and tokenizer data. [The 8B model card](https://huggingface.co/mlx-community/Qwen3-8B-4bit) and [the 14B model card](https://huggingface.co/mlx-community/Qwen3-14B-4bit) identify the upstream Qwen models and report conversion with MLX-LM 0.24.0. |

Stillwick uses those already trained and quantised checkpoints for inference. Setup performs no training, fine-tuning or conversion. The model cards describe the original conversion tool. The installed MLX-LM version runs inference. Git has neither the upstream training corpus nor enough information to recover these exact weights if both the published files and all saved copies disappear. A replacement checkpoint or conversion would require new hashes and repeat testing. The separate personal history, prior plans and village progress belong to the village backup.

### How setup works

1. [setup.sh](setup.sh) checks the host and memory. [runtime.sh](runtime.sh) verifies both native archives and all wheel files before installing. It unpacks the pinned interpreter, creates a dedicated virtual environment, and runs uv offline against only the supplied wheels with hash checking, no source builds and no dependency resolution beyond the explicit pins. A final `uv pip check` checks compatibility.
2. [fetch.py](fetch.py) requests each manifest file over HTTPS at its pinned revision or copies it from the kit. It verifies the SHA-256 of each file before making it available in a hidden partial directory. A retry reuses verified files. Only after the full set passes does the directory acquire its final name. No model code is downloaded.
3. A fresh online setup has the following layout under `~/Library/Application Support/StillwickModels`. The two model directories are optional independently.

```text
Installers/                    two tool archives and wheels/ with 40 wheel files
cpython-3.12.11-20250723/      base interpreter used by a new mlx environment
mlx/bin/python                 interpreter launched by the companion
Qwen3-8B-4bit/                 nine verified model files
Qwen3-14B-4bit/                ten verified model files
```

An older installation may point at a uv-managed interpreter elsewhere in the account. Check `mlx/pyvenv.cfg` before retiring it. A matching existing environment can be reused. Re-running setup validates input files and dependency compatibility, without auditing every previously installed executable. To recover from damage or to check a clean reconstruction, quit the companion and move the existing **StillwickModels** directory to a safe backup location first. Keep the separate **Stillwick** directory containing the village intact. A fresh environment avoids carrying over any machine-specific paths or packages.

## Save an offline kit

After successful online setup, preserve **Installers** plus each desired **Qwen3** directory. A machine provisioned before installer caching can populate Installers by running online setup again. Existing complete model files are checked in place. The following example archives 8B to a new directory on a mounted backup volume. Replace the volume and size as needed. Include the second model folder if you want both.

```bash
root="$HOME/Library/Application Support/StillwickModels"
kit="/Volumes/Backup/Stillwick-MLX"
size=8
mkdir "$kit" && /bin/cp -Rc "$root/Installers" "$root/Qwen3-${size}B-4bit" "$kit/"
```

Take the Git checkout as well. On a clean Mac, run the same setup command with the kit directory as the second argument. This path requires the whole kit locally. It fails on a missing or damaged input without fetching a replacement. The kit may remain read-only. Offline installation uses Installers directly on the source volume and rebuilds the environment in the new account.

```bash
bash Mac/Language/setup.sh 8 "/Volumes/Backup/Stillwick-MLX"
```

Hash failures require a trusted replacement for the affected file. Preserve the suspect copy separately. Avoid changing a pin to make a mismatch disappear. A partial download may leave a hidden staging directory. Re-running the same command rechecks complete shards and starts any missing file again. Store the original wheels, tools and weights with your backup. Copying just `mlx` can leave broken paths to the old machine.

## Verify the rebuild offline

With the companion stopped, use the size you installed. The final command submits one artificial decision directly to the bundled helper source. It opens no village file. Expect a ready record with ID zero, progress records and a final ready record with ID one, a choice of 0 or 1 and an intention. The helper exits at the end of the input. Exact choices, timing and memory can vary.

```bash
root="$HOME/Library/Application Support/StillwickModels"
size=8
"$root/mlx/bin/python" -I -B Mac/Language/fetch.py "$size" --verify
"$root/mlx/bin/python" -I -B Mac/Language/infer.py "$root/Qwen3-${size}B-4bit" <<'JSON'
{"id":1,"context":"A baker has finished the morning orders.","options":["Share a loaf with the post worker","Save the loaf for supper"],"tokens":8}
JSON
```

### Check a backup without touching your installation

To repeat the clean-home test on a Mac with `/usr/bin/sandbox-exec`, run this from the checkout. Replace the kit path and size. The subshell creates and removes its own temporary home, denies network access for setup and verification, and runs the real GPU helper on a single synthetic request. Plug in before testing and allow room for a second copy.

```bash
(
    set -eu
    kit="/Volumes/Backup/Stillwick-MLX"
    size=8
    trial=$(mktemp -d "${TMPDIR:-/tmp}/stillwick-model.XXXXXXXX")
    trap 'rm -rf "$trial"' EXIT
    root="$trial/Library/Application Support/StillwickModels"
    offline() {
        /usr/bin/env -i HOME="$trial" PATH=/usr/bin:/bin:/usr/sbin:/sbin TMPDIR="$trial" \
            /usr/bin/sandbox-exec -p '(version 1) (allow default) (deny network*)' "$@"
    }
    offline /bin/bash Mac/Language/setup.sh "$size" "$kit"
    offline "$root/mlx/bin/python" -I -B Mac/Language/fetch.py "$size" --verify
    offline "$root/mlx/bin/python" -I -B Mac/Language/infer.py "$root/Qwen3-${size}B-4bit" <<'JSON'
{"id":1,"context":"A baker has finished the morning orders.","options":["Share a loaf with the post worker","Save the loaf for supper"],"tokens":8}
JSON
)
```

### Reconstruction evidence

On 31 December 2026, an M3 Pro with 36 GiB running macOS 27.3.1 rebuilt the runtime in an empty test home with only system directories on the search path. A macOS sandbox denied network access to the entire offline setup, verification and inference process. Both sizes passed, including the one-request GPU test above. All 40 installed versions and wheel metadata matched the existing environment. All 19 model files across the two sizes passed verification. Separate negative tests rejected a modified wheel, a missing wheel and a modified model file.

For that offline kit the 42 runtime archives came from the pinned publishers. Model files came from verified local copies. A separate online test fetched both native archives, 38 wheels and the eight 8B configuration, tokenizer and index files. It reused the two largest wheels and the existing 8B weight shard to avoid a second large transfer. These trials used isolated homes on the same Mac. They did not exercise a second machine, macOS 15, an external disk or a complete repeat download of the weight shards.

## Use in the companion

Choose **Local Language Model** in the leaf menu. **Automatic** prefers the largest installed compatible model. Pick **Qwen3 8B** to spend less memory or **Off** to keep just the simulation and Metal comparisons. The existing **On-Device AI for Plans, Visits and Mutual Aid** switch stops the whole worker. Quit the app before removing either weights folder or the private runtime. Keep the separate `Stillwick` folder, which holds the village.

## How appointments work

1. The owner takes one frozen snapshot when the schedule offers a meaningful choice. The existing direct ranker must have a unique winner. A tied ranker abstains. The [brief](../Village/Thought.md) can draw on up to four firsthand memories and a previous intention. A public choice involving several decision makers exposes only the proposals and time.
2. [MLX](infer.py) runs Qwen3 locally on the GPU. The app supplies an absolute local model directory to one isolated Python process over anonymous pipes. Offline mode, local files only and disabled remote code apply before loading. No HTTP listener, cloud fallback, raw text log or model access to the ledger. Keep the user-owned runtime and model directories trusted.
3. For each appointment the helper permutes the choices using the half-hour revision. It builds a fresh key/value cache, processes the prompt in chunks of up to 256 tokens, then generates a short prospective sentence with greedy decoding. Thinking mode is disabled. The limits are 1,536 prompt tokens and 30 generated tokens at 14B or 48 at 8B. Two constrained continuations select an action letter and one of five intentions. The sentence stays in the child. The cache ends with the request. The child returns only the request number, selected index, purpose and measurements.
4. [StrategicPlanning](../Village/StrategicPlanning.swift) compares whole rounds from the CPU and bounded seasonal adjustments from Metal. With a valid reply, a matching earlier intention adds up to 0.6 to a later option. The current suggestion adds 1.5 to its primary option. These weights are experimental. A stronger forecast can keep a different choice. A separate evening visit is still ranked independently. **Changed** compares identical completed forecasts, seasonal adjustments and earlier intentions with and without the fresh suggestion.
5. Only a winning suggestion can store a follow-up. The owner rechecks the live menu and reconstructs the named choice from the village vocabulary. The [reader](../Village/LanguageDecision.swift) receives a compact decision, checks the revision and reconstructs the same record without inference. A receipt identifies a plan. Normal rules still decide whether anyone can travel, pay or complete it. The newest 24 records survive a restart. A resident’s last intention can guide the next compatible choice for up to seven watched days.

## Between appointments

The same MLX process handles one [resident](../Village/ResidentContext.swift) at a time. A private prompt can use that person’s own needs, experiences, estimates of other people, a previous preference and a shared proposal. An encounter reply needs its own evidence. A direct invitation can come from a goal or a feeling of loneliness and gets an independent response. At night the resident can reconsider a memory or set a priority for tomorrow. [A reminder](../Village/ReflectionReminder.swift) can carry a preference into a later single-person appointment. Multi-person proposals stay public.

On an available half hour, the [scheduler](../Village/CognitionScheduler.swift) has up to 12.5 seconds. It leaves 2.5 seconds before the next revision and normally skips a window shorter than six seconds. A warm measured decoder at 16 tokens/s or faster can use a window of at least 4.5 seconds. Appointment work gets first access. A completed decision can open the remaining time to another resident, up to three per half hour, subject to a new menu, a fresh policy check and the [relay limits](../Transport/Reflection.md). The [budget](../Village/CognitionBudget.swift) estimates output from the previous measured decode rate, with initial estimates of 13 tokens/s at 14B and 23 at 8B. Daytime reflections permit up to 124 generated tokens and night reviews up to 128. The worker weighs an initial preference, the strongest alternative and a practical consequence. Longer drafts also check for conflicting obligations. The private continuations share a single cache and deadline. Fixed cues and the two constrained selections are excluded from generated token totals. Only the action index and next aim can leave the worker as decisions. The owner validates the evidence and the revision again before accepting either.

For applicable social decisions, [the resident’s estimates](../Village/AgreementForecast.swift) and their own spare resources enter [a GPU stress test](forecast.py) in the same MLX process. A grid varies the demands on both reserves from zero to three, willingness across 16 thresholds and attendance across 32 thresholds. Each plan sees all 8,192 cases. The private menu includes counts in the permuted option order. Those counts depend on chosen thresholds. They have no calibrated probability interpretation. Keeping one’s distance, cancelling and making amends receive no financial forecast. The simulation checks all real consents, dates and transfers independently.

For a conversation, the worker discards the private cache and creates a fresh one for [a public turn](dialogue.py). It receives a shared topic, manner and direction corresponding to the selected action. No private draft, free-form message from the other resident or household balance is supplied. The separate pass can spend up to 28 of the remaining tokens on direct speech. The displayed input count includes its prompt, and generated totals and average decoding rate include its output. The two residents answer on separate requests. The second sees the structured invitation, never a pasted quotation.

[DialogueCue](../Village/DialogueCue.swift) checks length, punctuation, character set and some obvious mismatches with the action. These checks cannot guarantee meaning. An inappropriate or incomplete sentence may be omitted. The typed decision stands either way. The journal, local save and receipt may contain this short public wording. Private drafts remain transient. The saver shows state changes and retains the ambient soundscape.

## When work stops

Active playback, external power, nominal thermal state, headroom and accessibility checks remain in force. The desktop waits for 120 idle seconds and the confirmed saver waits for two. The companion prepares one model during eligible playback, including watched nights. It releases the helper on pause, loss of eligibility or a model change. A cold or absent model never delays a scheduled choice. The 00:30 outlook retains its simulation-only search. Other free night slots can serve residents without changing their movements.

The CPU has up to eight utility tasks, 8,192 futures and 5.5 seconds. MLX and CPU run concurrently. A warm daytime decision may use up to eight seconds, shortened near the schedule boundary or the rolling minute allowance. [Stage 19](../Village/PlanningHeadroom.swift) samples the one-minute system load divided by the active processor count at most every two seconds on the owner clock. With a configured model on disk, the rolling allowance is 54 seconds at ratios up to 0.50, declining linearly toward 20 seconds just below 0.85. Unknown or higher load vetoes new work. The non-language planner retains its 16 seconds. Completed attempts count even when rejected. Model planning reserves only the time that fits as older work leaves the rolling minute. Actual request time can be much lower on quiet streets, under contention or while compiling. The cap excludes startup and the independent saver meter. Startup has a separate 30-second timeout. The worker abandons an interrupted or malformed exchange, backs off for 60 seconds after failures and discards stale results. These safeguards are not a measured power budget.

The [worker](infer.py) samples MLX active and peak allocations in whole MiB at load, at request start, after each prompt chunk, every four draft tokens and after releasing the draft cache and logits. These readings cover the local child’s MLX allocations. The [reading](../Village/LanguageReading.swift) carries active memory as an optional eighth field. Older recordings keep their peak measurement. No extra polling or inference is required.

The [saver meter](../Saver/Feed.md#reading-the-dial) and **Village Journal → Live** show the model name, input and generated token counts, average decode speed, elapsed inference time and latest active allocation. The journal also shows the peak since the child started. Inference time includes prompt processing and both constrained selections. The saver needle times a separate intention kernel. Neither speed nor command time estimates total GPU utilisation.

[LLM activity](../Village/InferenceTelemetry.swift) counts the part of the last 60 seconds spent inside actual local requests, including partial and interrupted calls. A successful reply increments the session’s count for the current village day even if the simulation subsequently discards it. Queue depth counts other candidates in this half hour. The owner clears them after dispatch completes and re-evaluates the evidence next time. The model can wait when idle checks fail, the time budget is spent, no event qualifies or the next slot has yet to open.

See [Stage 19 comparison and checks](../Tests/Adaptation.md), [Stage 18 checks and limitations](../Tests/Initiative.md), [Stage 17 timings and limitations](../Tests/Cognition.md) and the [Stage 16 comparison](../Tests/Thinking.md).
