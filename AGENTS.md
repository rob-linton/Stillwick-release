# Working on Stillwick

Read [DESIGN.md](DESIGN.md) and the relevant linked section before changing code, art, sound or plans. Apply the design brief when choosing between approaches. Consult [PLANS](PLANS/README.md) for implementation details.

- Follow Rob’s latest explicit direction. Update the guide and any conflicting plan when a design decision changes. Keep prototype choices and unverified targets distinct from requirements.
- When village behaviour, life stages or AI choices change, review [the saver scroll](Mac/Tools/ScrollText.swift) in the same stage. Update its wording to describe what people can see in the working build and check the [rendered scroll](MAC.md#the-village-scroll).
- Work in reviewable stages. Keep independently editable sources and shared logic modular. Avoid monolithic files. Follow [.gitattributes](.gitattributes) for large assets.
- A fresh checkout must be enough to reconstruct the project. Commit the inputs, recipes and checks. For anything outside Git, update [REBUILD.md](REBUILD.md) or a linked guide in the same change. Record exact sources, versions, hashes, prerequisites, commands, destinations and how to verify the result. Document backup and restore for unique state that cannot be generated. Never depend on untracked helpers, a warm cache or personal files.
- Run the checks relevant to the change. Show a preview for visible or audible work. Report what was tested, including any macOS or hardware checks still outstanding.
