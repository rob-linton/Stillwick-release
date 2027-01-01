# Rebuild Stillwick from source

Start here on a new Mac or after losing the build directory. The only inputs for a working native village are this revision’s ordinary Git files and Apple’s development tools. The commands below can run without an existing village, a previous build or a model installation.

| What you want back | Required inputs | Procedure |
| --- | --- | --- |
| App, screen saver, packed motion and scroll | Ordinary checkout, Apple silicon, macOS 15 or newer, Apple developer tools | [Native build](#build-and-check-the-native-pair) |
| Browser studies | Ordinary checkout with its original folder structure | [Play the media](ASSETS/Rebuild.md#play-the-checked-in-media) |
| Authoring layers, paintings, movies, gestures and sound | Full Git LFS checkout or hydrated source snapshot, the npm lockfile and production tools | [Asset rebuild](ASSETS/Rebuild.md) |
| Five CPU scoring tables | Checked-in training programs, their seeds, Python and NumPy | [Check the scoring tables](#check-the-scoring-tables) |
| Optional Qwen3 inference on Metal | Verified third-party archives and model files, from the network or an offline kit | [Local model setup](Mac/Language/README.md) |
| Tests, screenshots, meter recording and clips | Matching bundles, optional weights, FFmpeg for clips | [Recreate the gallery](Mac/Tests/RecreateGallery.md) |
| A particular village, its register and preferences | Private backup made before loss or upgrade | [Recover a village](Mac/Recovery/README.md#preserve-a-village) |

The [stage release guide](Mac/Recovery/Stages.md) covers isolated builds, verification, paired installation and rollback.

## Choose the revision

Keep the full Git commit ID with each release. Build the app, saver, helpers and tests from that **same revision**. A branch name can move. If the desired commit has only been saved locally, use that repository or its [portable source snapshot](Mac/Recovery/README.md#make-a-portable-source-snapshot). A fresh clone from GitHub can only recover published commits.

Install Apple’s [Command Line Tools](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools) with `xcode-select --install` or use an installed Xcode toolchain. Once it is ready, run the following in Terminal. Substitute a local repository path for the URL when using a local branch.

```sh
GIT_LFS_SKIP_SMUDGE=1 git clone https://github.com/rob-linton/Stillwick-release.git Stillwick
cd Stillwick
git branch -a
git rev-parse HEAD
```

Use `main` for the current release. The [Stage 23 research branch](https://github.com/rob-linton/Stillwick-release/tree/stage-23/a-village-that-questions-itself) preserves the inquiry experiments. For a specific release, set `revision` to its full commit ID, then run `GIT_LFS_SKIP_SMUDGE=1 git switch --detach "$revision"`. Check `git rev-parse HEAD` against the recorded ID. From a portable archive, verify [its checksum and revision](Mac/Recovery/README.md#make-a-portable-source-snapshot) instead and enter the extracted directory. Run the remaining commands from the folder containing this guide.

### Get the editable masters

Skip this step for playback, the app, the saver and MLX. For production, install [Git LFS](https://git-lfs.com/) and run the following in the checkout. The portable snapshot already contains the full files.

```sh
git lfs install --local
git lfs pull
git lfs fsck --objects --pointers
git lfs ls-files --long
```

Expect a `*` by each materialised master. A `-` means the working file still contains a pointer. A small file beginning with `version https://git-lfs.github.com/spec/v1` cannot be used as a painting or a recording. Retrieve that exact object from the LFS store or the verified snapshot. A Git pointer records the SHA-256 and size, which can check a replacement but cannot recover its contents. See [the file rules](.gitattributes) for the split between ordinary Git and LFS.

## Build and check the native pair

Use a clean folder. Leave several GiB available for the two bundles and intermediate artwork. A clean build on the reference Mac produced about 4.9 GiB of bundles. Rebuilding beside an existing pair requires additional space. These commands do not install the saver or open the companion.

```sh
sw_vers
xcode-select -p
xcrun --sdk macosx --show-sdk-version
xcrun --sdk macosx swiftc --version
bash Mac/build.sh
bash Mac/test.sh --bundles-only
```

[The build](Mac/build.sh) compiles the Swift packers, derives resting cells and movement pages from the shipped drawings, typesets the scroll from the paper and [text](Mac/Tools/ScrollText.swift), compiles both arm64 hosts, copies the helper only to the companion and signs both bundles locally. It creates the following outputs.

- `Build/Stillwick.app` owns the simulation, storage and any MLX worker.
- `Build/Stillwick.saver` contains the matching projection, artwork and sound.

The fast checks verify signatures, bundled files, motion pages, display layout, walk clock, resident registration, media, saver preview and scroll placement. Expect **Both signed bundles passed the resource and playback checks.** For all ordinary engine and playback suites run `bash Mac/test.sh`. On AC, after setting up the selected model, `STILLWICK_TEST_GPU=1 STILLWICK_TEST_LLM=14 bash Mac/test.sh` includes the hardware trials. Use `8` for the smaller model. See [the test record](Mac/Tests/Thinking.md) for the meaning of the results.

**Before opening either bundle**, preserve any [existing village](Mac/Recovery/README.md). A genuinely new account creates a village on first use. To install the pair and set the calendar, display behaviour and sound, follow [the Mac guide](MAC.md#see-the-animation). Local signatures are recreated by the build. Distribution identities, notarisation credentials and system settings do not belong in the source archive.

## Recreate the local AI

The scheduled simulation, Metal kernels and the five small scoring tables ship as source. No previous session, personal data or training run is required for playback.

For the optional language model run one command on an eligible Mac. This installs a private arm64 runtime and verifies the selected weights. It does not require Homebrew, system Python or an existing uv installation.

```sh
# 32 GiB or more
bash Mac/Language/setup.sh 14
# Alternatively, 16 GiB or more
bash Mac/Language/setup.sh 8
```

For offline recovery, append the path to the [model kit](Mac/Language/README.md#save-an-offline-kit) as the second argument. Both sizes share one runtime under `~/Library/Application Support/StillwickModels`. Keep the kit outside the checkout with the source archive. The [runtime installer](Mac/Language/runtime.sh), [wheel manifest](Mac/Language/requirements.txt) and [model manifest](Mac/Language/Models.json) pin the exact inputs and their checksums. Run [the offline verification](Mac/Language/README.md#verify-the-rebuild-offline) to confirm an actual GPU response.

The exact pretrained Qwen3 weights cannot be inferred from source code, a hash or a prompt. Rebuilding the worker requires those published bytes from the recorded revisions or a preserved kit. Original illustrations and recorded sounds likewise have to survive as media. The [asset guide](ASSETS/Rebuild.md) identifies the earliest available sources and how to reproduce the shipped edits.

### Check the scoring tables

Use the Python installed above, or a separate CPython 3.12.11 environment with NumPy 2.6.0. To provision the same locked environment without the language weights, run `bash Mac/Language/runtime.sh` first. The training programs use synthetic examples and fixed seeds. Run in a subshell so a failed check stops the sequence.

```sh
(
    set -eu
    py="$HOME/Library/Application Support/StillwickModels/mlx/bin/python"
    for name in Tea Help Story Goal Place; do
        "$py" -B "Mac/Tools/${name}Training/train.py" --check
    done
)
```

To regenerate, omit `--check` in a disposable checkout, then inspect `git diff -- 'Mac/Village/*Weights.swift'`. Compare the generated tables before accepting any floating-point differences. See the [tea training notes](Mac/Tools/TeaTraining/README.md) for the reference environment and scoring method.

## Regenerate evidence

For Stage 23 follow [the build and verification steps](Mac/Tests/Review.md), [street preview recipes](Mac/Scenes/Fieldwork.md) and [journal gallery](Mac/App/Research.md). All new art is drawn in Swift from the existing inputs. The [private review cues](Mac/Language/review.py), [Metal kernel](Mac/Language/research_grid.py) and [C++ reference](Mac/Tests/Stage23/grid_reference.cpp) are in Git. Use the same [pinned MLX environment and model manifest](Mac/Language/README.md). With that environment installed, run `"$HOME/Library/Application Support/StillwickModels/mlx/bin/python" -I -B Mac/Tests/Stage23/grid_test.py` on external power. Only [a private backup](Mac/Recovery/README.md) can recover a particular village. Pair format 16 with the Stage 22 binaries when rolling back.

For Stage 22 follow the [compromise checks](Mac/Tests/Deliberation.md) to rebuild both bundles, all four street films, the scroll, comparison and journal previews, the worker trials and matched replays. The new [Metal grid](Mac/Language/policy_stress.py) ships inside the companion with the existing sources. The pinned MLX installation, weights and artwork are unchanged. All new drawings are source code. A [private format 15 snapshot](Mac/Recovery/README.md) and the matching Stage 21 app and saver are needed to undo a format 16 upgrade.

For Stage 21, use the [governance recipe](Mac/Tests/Governance.md). The [policy comparison](Mac/Language/policy.py) ships alongside the four existing companion worker files and uses the same [pinned MLX environment and weights](Mac/Language/README.md). Council props are procedural Swift drawings on the existing family poses. The build packs the scroll and animation inputs. Regenerate the projections, visual reviews, journal, trial and research report using that recipe. No additional downloads are required. The [private archive](Mac/Recovery/README.md) and matching Stage 20 bundles are needed to roll back a format 15 save.

For Stage 20, follow the [public work checks](Mac/Tests/Organisation.md) after the ordinary build. A fourth companion-only module, [civic.py](Mac/Language/civic.py), uses the existing pinned MLX environment, GPU and model. The [site drawing](Mac/Scenes/GatheringPlan.swift) is built from code and existing actor assets. No new downloaded inputs are needed. Regenerate the model trial, signed bundles, scroll, journal, gesture clips and controlled comparisons with the commands in that guide. Keep the verified format 13 village backup private for rollback.

For Stage 19, use [the adaptation recipe](Mac/Tests/Adaptation.md) after building both bundles. The three isolated worker modules [infer](Mac/Language/infer.py), [dialogue](Mac/Language/dialogue.py) and [forecast](Mac/Language/forecast.py) ship only in the companion. They use the same [pinned runtime and model files](Mac/Language/README.md). No new weights or artwork are required. The [gesture clips](Mac/Scenes/Cooperation.md), seeded ledgers, studies, gallery and measured trials rebuild from Git and the documented assets. The only unique history is the [personal village and preferences](Mac/Recovery/README.md). Keep a verified format 12 backup if returning to Stage 18.

For Stage 18, build both bundles first. The [meeting and inference checks](Mac/Tests/Initiative.md) give the complete recipe for the seed, optional model, backup rehearsal and previews. Both worker modules and all prompts are in Git. The new motion uses the same packed poses. No additional weights, art or saved history are needed. The review movie requires FFmpeg.

```sh
bash Mac/Tests/Stage18/check.sh --long
bash Mac/Tests/Stage18/review.sh
bash Mac/Research/run.sh --verify
```

[The gallery recipe](Mac/Tests/RecreateGallery.md) compiles the test owner, projection and renderers from tracked files. Use a new directory for each capture. With the optional 14B model and FFmpeg installed, for example, run the following on AC.

```sh
bash Mac/Tests/Stage16/recreate-gallery.sh Build Build/Gallery --mlx 14 --movie
bash Mac/Tests/Stage16/recreate-gallery.sh Build Build/Reflections --mlx 14 --reflect --movie
STILLWICK_TEST_LLM=14 bash Mac/Tests/Stage17/check.sh
```

For a model-free rebuild use the first gallery command without flags and run `bash Mac/Tests/Stage17/check.sh`. The [Stage 17 checks](Mac/Tests/Cognition.md) generate a fresh village from a seed. Only the optional migration rehearsal requires a personal backup. Previous stages have their own `Mac/review*.sh` scripts and [test notes](Mac/Tests). A fresh run produces new measurements. Preserve the original recording separately if the exact timings matter. Private saves, device logs and user preferences stay out of Git.

## What was checked

On 31 December 2026 a separate local clone of Stage 16 started with no Build directory, npm installation or prior Swift module cache. The native build used an empty HOME and the Apple tools on the system path. The Mac was an M3 Pro running macOS 27.3.1, Xcode 26.0.1, macOS SDK 26.0 and Apple Swift 6.2. The bundle checks passed. Other Macs still need hardware trials.

The asset test first failed with an LFS pointer in place of East.png, then passed after the LFS pull. A fresh npm install used the checked-in lockfile. All five Swift scoring tables matched their Python checks. Both model sizes ran a synthetic inference from a fresh home with network access denied. A private recovery rehearsal preserved the saved tick and rejected a corrupted copy and an existing destination. See the linked guides for remaining limits.

For future changes, preserve every new required input in Git or Git LFS where possible. If an input must remain external, commit its source, exact version, integrity check, acquisition or generation steps, destination and a reconstruction test. Keep this index and the relevant recipe together with the change.
