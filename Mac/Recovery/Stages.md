# Release one Stillwick stage on a Mac

[Delivery plan](../../PLANS/07-delivery.md) · [Build inputs](../../REBUILD.md) · [Backup and recovery](README.md) · [Playback](../../MAC.md)

## Before you start

This guide is for maintainers testing a paired upgrade on a Mac that already runs Stillwick. For a first build, use [the setup guide](../../MAC.md#first-build). Use a disposable account for rehearsals. Keep backups, test captures, logs and release records outside version control.

The optional installer replaces the companion and screen saver together, selects Generations and enables sound in both components. Review the [install script](stage.sh) and [checks](StageChecks.sh) first. Back up the village and its preferences and keep both previous bundles. A newer save can be incompatible with an older build.

## Checkpoints and recovery

1. Check for an existing run, a pending install and an unfinished branch. Fetch the named remote and inspect both remote refs and the local working tree. Keep the stage number, branch, tested SHA, merge SHA, backup paths, build path, results, installation record and next action in a private record under ignored `Build/Releases/`. Reconcile this with the remote and the running app on every retry. If installation is pending for a published stage, resume there.
2. Follow [Preserve a village](README.md#preserve-a-village) when the saver and companion are idle. Keep the backup off Git. Reopen the original companion after the snapshot. Create one numbered branch from the verified published main. Define the measured goal before development. Never build directly over the running bundles.
3. In a new private directory under `Build/`, copy the current `Mac` folder and link `Motion` to the checkout. Run `bash Mac/build.sh` and `bash Mac/test.sh` **in that directory**. Use the stage-specific checks and preview recipes too. Rehearse migration on a copy. Inspect every failure. Preserve the coverage of older fixtures as the engine changes. Compare the source copy with the checkout before committing. Keep a record of which checks ran on which hardware and which are outstanding.
4. After the gates pass, commit the reviewed stage files, leaving a clean checkout. Set `candidate` to the absolute path of the isolated **Build** directory containing both signed bundles and `backup` to the absolute path of the verified backup. From the repository root run the command below. The receipt records the committed Git tree and both code directory hashes. It does not prove that tests ran or that the copied sources matched. Keep the test record separately.

```bash
bash Mac/Recovery/stage.sh record "$candidate" "$backup"
```

5. Push the stage branch to the existing origin. Verify the remote SHA and check the configured workflow for that exact revision. Resolve any failing checks on the stage branch. Refresh main, respect protection rules and merge the tested branch without rewriting published history. A merge commit should have the identical tree. Rebuild and retest any different tree. Push main, verify the remote refs and ancestry, then check publication results. A failed push, unresolved conflict or unverified build leaves this stage open.
6. Once publication is verified, run the following in the original checkout on the published main. Do not call the installer from CI. The second command is read-only with respect to the installation. It works on an already deployed pair.

```bash
bash Mac/Recovery/stage.sh install "$candidate" "$backup"
bash Mac/Recovery/stage.sh verify "$candidate" "$backup"
```

The [driver](stage.sh) uses the [host helper](PairHost.swift) and [verification checks](StageChecks.sh). It requires an existing selected Stillwick installation, the logged-in owner's account, macOS on Apple silicon, the Xcode tools from the build guide and one local APFS volume for both destinations. If the desired version and settings already match, it verifies them without replacing files. An active saver host or another installation defers a swap.

The helper requests a normal quit. The installer makes a **second** backup including preferences, compares SQL dumps with the stopped village and runs [the migration replay](../Tests/Stage17/MigrationTests.swift) on a disposable copy. Update that replay for every new save format. Three directory exchanges retain the old companion and both old saver copies in the printed private release folder. Each exchange is atomic. They are not a single transaction. A normal exchange failure reverses earlier swaps. The installer enables Stillwick sound in the companion and saver, selects Generations and opens the new companion in the background. It checks code signatures, the saver path, the same stable owner, identity, seed, pace and nondecreasing village time. A private copy is used to read the running checkpoint. A paused village may need to resume before a changed pace is saved. Recheck an outstanding verification without reinstalling.

## Interrupted installation

Inspect `Build/.stage-install` and the latest `Build/Releases/Swap.*` before a retry. Clear a stale empty lock directory only after checking no installer is running and reconciling the copies. `Release.txt` contains the target commit followed by old app, old saver, new app and new saver CDHashes, in that order. Compare against `codesign -dv --verbose=4` on each path and verify each signature. `backup.path` identifies the stopped snapshot. `swapped` and `verified` are progress markers. A missing marker alone does not prove that the swap never happened.

Keep all copies on an ambiguous failure. If the new pair started, it may already have advanced the schema. Never launch old code against that database. To revert, preserve the latest state separately, follow the [recovery procedure](README.md), and use the previous companion from `Companion/Stillwick.app`, its build saver from `Companion/Stillwick.saver`, the user saver from `Installed/Stillwick.saver` and their matching pre-upgrade village. Check for new progress before any restore. Do not discard an owner's newer village automatically. Keep rollback material private. Remove only disposable build copies after verification and retain preview evidence and recovery inputs.
