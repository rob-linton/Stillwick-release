# Stillwick security and privacy

## Scope

Security fixes target the current main branch. Earlier stages preserve the experiments and may behave differently. The [build instructions](MAC.md#first-build) cover the Mac companion and the screen saver. Build from reviewed source. The [local build](Mac/build.sh) uses ad hoc signing, which does not verify a publisher.

## Local state

The companion and screen saver can share a village clock. A village save, its journal and recent application logs can contain details of a particular session. Reproduce issues with a disposable village. Share a seed and simulation tick where possible. Keep personal desktop captures, home directory paths and local identifiers private.

Use disposable test villages for the [local checks](Mac/Tests/Places.md). Leave all optional `STILLWICK_STAGE*_SNAPSHOT` variables unset for normal testing. For an upgrade rehearsal, use a standalone backup from a test account. Keep saves, SQLite journals and generated previews outside Git.

The [guest model](Mac/Tools/TeaTraining/README.md) uses generated training examples and a compiled table. The local test suite checks model decisions and replay behaviour. It does not require production accounts. The [media credits](CREDITS.md) describe the supplied sound, artwork and optional master files.

## Local inference and experiments

The [optional MLX runtime](Mac/Language/README.md) uses pinned dependencies and model revisions. Keep weights, runtime kits and private inference traces outside version control. The [controlled comparison](Mac/Tests/Research.md) uses synthetic villages. The [paired upgrade](Mac/Recovery/Stages.md) can replace local installations and change preferences. Use a separate account for rehearsals and keep recovery material private.

## Report a security issue

Use **Security → Report a vulnerability** on GitHub when it is available. Otherwise contact Rob Linton privately. If you need a private channel, ask for one without describing the issue in public.

Include the revision, affected component and a minimal example using synthetic data. Keep credentials, personal data, captures and private logs out of public issues. Revoke any exposed credential at its issuer.
