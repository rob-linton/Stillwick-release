# Stage 16 · The thinking village

Stillwick can use a local language model for an appointment and a follow-up intention. It also runs a [Metal comparison of the available actions](../Village/MetalStrategy.md). The existing [forecast](../Village/Foresight.md) still estimates the consequences of each choice. No extra display starts another planner.

## Run on Apple silicon

The app and saver build and run without Python or weights. For language inference use macOS 15 or newer and install [uv](https://docs.astral.sh/uv/) first. Quit the companion before changing the environment. Run one of these from the repository root while connected to the internet.

| Local model | Minimum unified memory for this trial | Setup |
| --- | ---: | --- |
| [Qwen3 14B, 4-bit](https://huggingface.co/mlx-community/Qwen3-14B-4bit/tree/a4d9b2df59d2c150bef02fcbe0d91046b7ca33a4) | 32 GiB | `bash Mac/Language/setup.sh 14` |
| [Qwen3 8B, 4-bit](https://huggingface.co/mlx-community/Qwen3-8B-4bit/tree/545dc4251c05440727734bcd94334791f6ab0192) | 16 GiB | `bash Mac/Language/setup.sh 8` |

These are admission thresholds for the prototype. Lower-memory Macs retain the simulation and the supported Metal paths. Setup provisions a private arm64 Python 3.12.11 environment with [pinned wheels](requirements.txt) and verifies every model file against [the manifest](Models.json). The two downloads share one runtime. Together they take about 12 GiB. Only setup needs the network. Neither the build nor the companion runs setup. Weights, Python packages and the village all live outside Git.

The model directory is `~/Library/Application Support/StillwickModels`. To verify a model offline, run the following with its size.

```sh
root="$HOME/Library/Application Support/StillwickModels"
"$root/mlx/bin/python" -I -B Mac/Language/fetch.py 14 --verify
```

Choose **Local Language Model** in the leaf menu. **Automatic** prefers the largest installed compatible model. Pick **Qwen3 8B** to spend less memory or **Off** to keep just the simulation and Metal comparisons. The existing **On-Device AI for Plans, Visits and Mutual Aid** switch stops the whole worker. Quit the app before removing either weights folder or the private runtime. Keep the separate `Stillwick` folder, which holds the village.

## What the model decides

1. The owner takes one frozen snapshot when the schedule offers a meaningful choice. The existing direct ranker must have a unique winner. A tied ranker abstains. The [brief](../Village/Thought.md) can draw on up to four firsthand memories and a previous intention. A public choice involving several decision makers exposes only the proposals and time.
2. [MLX](infer.py) runs Qwen3 locally on the GPU. The app supplies an absolute local model directory to one isolated Python process over anonymous pipes. Offline mode, local files only and disabled remote code apply before loading. No HTTP listener, cloud fallback, raw text log or model access to the ledger. Keep the user-owned runtime and model directories trusted.
3. For each request the helper permutes the choices using the half-hour revision. It builds a fresh key/value cache, processes the prompt in chunks of up to 256 tokens, then generates a short prospective sentence with greedy decoding. Thinking mode is disabled. The limits are 1,536 prompt tokens and 30 generated tokens at 14B or 48 at 8B. Two constrained continuations select an action letter and one of five intentions. The sentence stays in the child. The cache ends with the request. The child returns only the request number, selected index, purpose and measurements.
4. [StrategicPlanning](../Village/StrategicPlanning.swift) compares whole rounds from the CPU and bounded seasonal adjustments from Metal. With a valid reply, a matching earlier intention adds up to 0.6 to a later option. The current suggestion adds 1.5 to its primary option. These weights are experimental. A stronger forecast can keep a different choice. A separate evening visit is still ranked independently. **Changed** compares identical completed forecasts, seasonal adjustments and earlier intentions with and without the fresh suggestion.
5. Only a winning suggestion can store a follow-up. The owner rechecks the live menu and reconstructs the named choice from the village vocabulary. The [reader](../Village/LanguageDecision.swift) receives a compact decision, checks the revision and reconstructs the same record without inference. A receipt identifies a plan. Normal rules still decide whether anyone can travel, pay or complete it. The newest 24 records survive a restart. A resident’s last intention can guide the next compatible choice for up to seven watched days.

## When work stops

Active playback, external power, nominal thermal state, headroom and accessibility checks remain in force. The desktop waits for 120 idle seconds and the confirmed saver waits for two. During eligible village hours from 05:00 through 18:59, the companion prepares a single model using existing playback samples. It releases the helper at night, on pause, on a power veto and on a model change. A cold or absent model never delays the current choice. The overnight prediction uses simulation only.

The CPU has up to eight utility tasks, 8,192 futures and 5.5 seconds. MLX and CPU run concurrently. A warm daytime decision may use up to eight seconds, shortened near the schedule boundary or the 16-second rolling minute allowance. This is elapsed worker time. The cap excludes startup and the independent saver meter. Startup has a separate 30-second timeout. The worker abandons an interrupted or malformed exchange, backs off for 60 seconds after failures and discards stale results. These safeguards are not a measured power budget.

In **Village Journal → Live**, prompt and output counts refer to the private draft. Tokens per second measures decode only. Inference time includes prompt processing and both constrained selections. Peak MLX is the highest MLX allocation in the current child, measured in MiB. The [saver dial](../Saver/Feed.md) times a separate intention kernel. The model’s live or last rate appears on its own line. Neither figure estimates total GPU utilisation.

See the [hardware trials, tests and limitations](../Tests/Thinking.md).
