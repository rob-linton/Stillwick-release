# Recover Stillwick

[Rebuild from source](../../REBUILD.md) · [Local model kit](../Language/README.md#save-an-offline-kit) · [Playback](../../MAC.md)

There are three independent recovery inputs. A source snapshot recreates the software and its media. The optional model kit preserves the published weights and runtime installers. A **private village backup** preserves the particular people, family register, supplies, choices and settings in your account. Replaying a seed or selecting Generations cannot recreate that history.

For paired upgrades, see [Release one Stillwick stage on a Mac](Stages.md). Keep the backup private.

## Make a portable source snapshot

Use a clean checkout of the desired commit with Git LFS installed. From the repository root run the following.

```sh
git lfs pull
git lfs fsck --objects --pointers
source_copy=$(bash Mac/Recovery/source.sh)
printf '%s\n' "$source_copy"
```

[The exporter](source.sh) checks tracked changes and compares each checked-out LFS file against the SHA-256 in Git. It archives only the paths committed at HEAD, with the full contents of the masters. The new directory under `~/Stillwick Backups` contains `Stillwick.tar`, `Revision.txt` and `Source.sha256`. This is a source snapshot with executable modes. It excludes Git history, installed dependencies, the optional model kit, ignored output, local settings and all village data. A plain Git bundle alone omits the LFS object store.

To recover from a trusted copy, set `source_copy` to the absolute path of that directory. Use an empty destination and verify before extracting.

```sh
(
    set -eu
    cd "$source_copy"
    shasum -a 256 -c Source.sha256
    cat Revision.txt
    dest=$(mktemp -d "$HOME/Stillwick-source.XXXXXX")
    tar -xf Stillwick.tar -C "$dest"
    printf 'Read %s/REBUILD.md\n' "$dest"
)
```

Open the extracted directory in Terminal. Start at **Build and check the native pair** in the rebuild guide. Skip the Git and LFS commands for an extracted source snapshot. Keep a separate clone if you need the commit history.

## Preserve a village

Dismiss the saver and quit the companion from the leaf menu so its latest checkpoint is flushed. Close its settings panel too. Run these commands **as the village owner** in the project folder, before opening a newer build. No administrator privileges are required.

```sh
backup=$(bash Mac/Recovery/village.sh backup)
printf '%s\n' "$backup"
bash Mac/Recovery/village.sh verify "$backup"
```

The [backup tool](village.sh) creates a new private directory under `~/Stillwick Backups`. It uses SQLite’s online backup operation from a read-only connection, checks integrity and the saved row, and hashes the following inputs. With no saved village the command stops. If either preferences domain has never been saved or cannot be exported the command prints a warning and omits that file.

| Private file | Origin or meaning |
| --- | --- |
| `Stillwick/Village.sqlite` | `~/Library/Application Support/Stillwick/Village.sqlite` with the checkpoint, deliveries, people, milestones and repairs. Copying just the main database while it is running can miss transactions. |
| `Preferences.plist` | Companion domain `com.rob-linton.stillwick.desktop` |
| `SaverPreferences.plist` | Current-host module domain `com.rob-linton.stillwick.saver` |
| `Revision.txt` | Git HEAD at backup time when available. Check the installed version separately if it differs from the checkout. |
| `Village.sha256` | Checksums of the files above. Earlier backups can omit the revision. |

Keep the entire directory together. A checksum catches accidental damage. Restore only from a trusted source. Keep at least one verified copy on another drive under your control. Local copies on the same Mac share its failure risk.

## Test or restore the database

Set `backup` to the full path of the verified backup. To rehearse without affecting playback, use a new folder under Build.

```sh
mkdir -p Build
trial=$(mktemp -d "$PWD/Build/Restore.XXXXXX")
bash Mac/Recovery/village.sh extract "$backup" "$trial/Stillwick"
```

The command verifies the manifest, creates a new directory, copies the database and compares its bytes and integrity. An existing destination is refused. For a format 10 rehearsal, the [Stage 17 check](../Tests/Cognition.md) compares the old fields and advances a private copy through 30 saves and reloads. For a format 9 rehearsal, the [Stage 16 migration test](../Tests/Thinking.md) also validates the ledger with the engine and advances a separate copy for 365 watched days.

For **actual recovery**, first dismiss the saver, quit every copy of the companion and close System Settings. Keep an independent backup of the current village. Use the following only in an account where the destination is absent. If it exists, preserve the whole existing application support folder separately before proceeding. Do not merge two village directories.

```sh
bash Mac/Recovery/village.sh extract "$backup" "$HOME/Library/Application Support/Stillwick"
```

Restore settings only if wanted. These commands replace the two Stillwick preference domains when the files exist. Recheck the manifest first.

```sh
(
    set -eu
    bash Mac/Recovery/village.sh verify "$backup"
    if test -f "$backup/Preferences.plist"; then
        defaults import com.rob-linton.stillwick.desktop "$backup/Preferences.plist"
    fi
    if test -f "$backup/SaverPreferences.plist"; then
        defaults -currentHost import com.rob-linton.stillwick.saver "$backup/SaverPreferences.plist"
    fi
)
```

Use a compatible companion and saver from the same revision. Stage 23 opens formats 1–16 and writes format 17. [Rehearse the migration](../Tests/Review.md) before opening your original. To roll back to Stage 22, restore the matching format 16 backup and both Stage 22 bundles. Stage 22 opens formats 1–15 and writes format 16. [Check an upgrade](../Tests/Deliberation.md) on a private copy. To return to Stage 21 restore both earlier bundles and the matching format 15 backup. Stage 21 opens formats 1–14 and writes format 15. [Rehearse Stage 21](../Tests/Governance.md) on a copy. To return to Stage 20, restore the matching format 14 backup and both Stage 20 bundles. Stage 20 opens formats 1–13 and writes format 14. [Test an upgrade](../Tests/Organisation.md) on a copy before launch. To return to Stage 19, restore the matching format 13 backup and both earlier bundles. Stage 19 reads format 12. Stage 18 reads formats 1–11 and writes format 12. Use the [migration rehearsal](../Tests/Initiative.md) to check a verified format 11 copy. Stage 17 and earlier builds need their own pre-upgrade backups. Let the app recreate `Village.lock` and the `Presentation` directory. Never copy an old presentation or lease to a new session.

Open the companion and compare the calendar, families and most recent milestones before enabling playback. Recheck **Local Language Model**, the calendar, overlay and sound choices. Select the saver and configure the inactivity delay and hot corners separately in macOS. The backup does not change system lock, volume, power or display settings. If the ledger fails validation, retain the original backup and try the corresponding older revision with a new extracted copy.
