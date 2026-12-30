# Village Journal

Open **Village Journal…** from the companion's leaf menu. A snapshot of the owner's village stays open until you refresh or close it. Browsing does not advance the clock, start a player, ask the local model another question or update a resident’s memory.

- **Chronicle** shows family milestones, including earlier entries in the saved register. Choose a year and season. The four latest recorded quarters include actual fruit picked and delivered, fish landed and loaves given. Earlier quarters can still show family events. Stage 08 had no seasonal totals, so an upgrade can begin partway through a quarter.
- **Families** lets you search by name, follow relatives and teachers, and read the events involving a resident. Earlier arrivals remain searchable when their register is available. Names link the two views.
- **Market** shows grain at the field and mill, sacks ready to travel, flour at the bakery and loaves on the counter. Choose **Recent work** for the last 36 entries or a repair number to follow the recorded steps in order. The [repair log](../Village/RepairLog.swift) keeps 64 linked entries in total. The oldest repair can be incomplete. The running village saves at short intervals. A tool advancing more than 36 market events between commits can lose older details.
- **Field Notes** shows [the baker’s midday choice](JournalHelp.swift), the latest recorded tea choice, how it was chosen and which cited memories the keeper still has. Compare neighbours’ own accounts. The local ranker scores eligible guests and can compare evening visits. Its inputs do not establish why one input mattered. A different, authored rule controls [winter gifts](../Village/Seasons.md).

## Data and presentation

[JournalWindow](JournalWindow.swift) takes a snapshot from the companion and asks a cancellable task to gather history and prepare the seasonal picture. [JournalArchive](JournalArchive.swift) uses the [owner’s storage queue](../Transport/VillageStore.swift) for at most 64 records per page. Decoding happens after the queue is released. There is no second SQLite connection. Current residents and the recent tail of events take precedence over the archive. A missing, invalid or unrelated archive leaves the current snapshot available with a warning.

[JournalView](JournalView.swift) connects the [chronicle](JournalChronicle.swift), [family browser](JournalFamilies.swift), [market ledger](JournalMarket.swift) and [research notes](JournalResearch.swift). [JournalArt](JournalArt.swift) draws from the installed artwork. No journal page runs inside the screensaver. See [the verification record](../Tests/Seasons.md) for the temporary register, concurrent save and offscreen window checks.
