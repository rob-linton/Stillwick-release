# Village Journal

Open **Village Journal…** from the companion’s leaf menu. The page stays still until you refresh or close it. Browsing never advances the clock, starts a player, calls the local model or changes a resident’s memory.

## Follow a favour

Choose **Chronicle → Favours**. Pick an entry with a return gift or a gift passed on to a third neighbour. The prose links the two dates only when the earlier transfer survives in the record. Select **On-device model** or **Village rules** beside the entry to open its [Field Notes](JournalChoice.swift). A longer sequence appears in gift order, with the giver, recipient and source of each choice. A visit between the same two residents is insufficient evidence of a link.

- **Chronicle** interleaves family milestones with the [32 most recent completed encounters](../Village/VillageStories.swift). Browse all years or choose a year and season. **Gatherings** includes arrivals by airship. A harvest feast also appears under **Favours** because the host shared one portion with the first guest. The four latest recorded quarters include fruit picked and delivered, fish landed and loaves given. Earlier quarters can still show family events.
- **Families** lets you find someone by name or follow links from the chronicle. **Household** shows who shares a home, its balance and pantry, income and spending since midnight, relatives and teachers. The 12 most recent household transfers supply the individual’s list of exchanges. These credits circulate separately from the market tills. **Company** shows the resident’s three strongest surviving ties, their own market memories and recent encounters. **Life & work** includes public milestones and a filter for lessons, succession and retirement.
- **Market** shows grain at the field and mill, sacks ready to travel, flour at the bakery and loaves on the counter. Choose **Recent work** for the last 36 entries or a repair number to follow the recorded steps in order. The [repair log](../Village/RepairLog.swift) keeps 64 linked entries in total. The oldest repair can be incomplete. The running village saves at short intervals. A tool advancing more than 36 market events between commits can lose older details.
- **Field Notes** shows each recent encounter, [the baker’s midday choice](JournalHelp.swift), the latest recorded tea choice and surviving eyewitness memories. The source describes how the village selected an action. Model inputs alone cannot establish which input changed the decision. A separate rule controls [winter gifts](../Village/Seasons.md).

## What the records mean

[Profiles](JournalProfiles.swift) describe sociability, generosity and curiosity from the resident’s own traits. Closest ties use that person’s affection, then distinct dates of contact. Affection can be one-sided. Only current role holders can see the corresponding market memories. A market day counts a day watched. The family date can move to another season overnight in Generations.

[Stories](JournalStories.swift) use saved identities, times and street assignments. An appointment first appears when it settles. Earlier encounters may disappear when the record fills. The family register keeps older milestones and names. Archived profiles never borrow a new resident’s finances or memories. Upgrades start new records at the migration date without reconstructing earlier gifts or meals.

[JournalWindow](JournalWindow.swift) takes a snapshot from the companion and asks a cancellable task to gather history and prepare the seasonal picture. [JournalArchive](JournalArchive.swift) uses the [owner’s storage queue](../Transport/VillageStore.swift) for at most 64 records per page. Decoding happens after the queue is released. There is no second SQLite connection. Current residents and recent events take precedence over the archive. A missing, invalid or unrelated archive leaves the current snapshot available with a warning.

[JournalView](JournalView.swift) connects the [chronicle](JournalChronicle.swift), [family browser](JournalFamilies.swift), [market ledger](JournalMarket.swift) and [research notes](JournalResearch.swift). [JournalArt](JournalArt.swift) uses the bundled artwork. No journal page runs inside the screensaver.

## Check the pages

On Apple silicon, after building the companion, run the [private replay](../Tests/Stage11/JournalChecks.swift) from the repository root. It alternates eligible direct model calls with ordinary rules over 64 watched days. It checks that pending meetings are absent, cause links stay ordered, people keep the correct homes and accounts, and reopening the register gives the same snapshot. This comparison bypasses physical idle admission. It does not measure installed energy use.

```sh
d=Build/Stage11/Journal
mkdir -p "$d"
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -whole-module-optimization -parse-as-library -Onone \
    Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
    Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
    Mac/Playback/TeaWorker.swift Mac/Transport/VillageStore.swift \
    Mac/App/Journal*.swift Mac/Tests/Stage11/Journal*.swift -o "$d/Check"
"$d/Check" "$PWD/Build/Stillwick.app" "$PWD/$d"
```

Review the PNGs in `Build/Stage11/Journal`. The [offscreen renderer](../Tests/Stage11/JournalPreview.swift) uses an unordered window and never opens the installed companion. See [the earlier verification record](../Tests/Seasons.md) for the temporary register, concurrent save and offscreen window checks.
