# Stage 23 companion and saver

The companion owns the village and runs the model. All displays in one
saver presentation share a read-only projection. The initial envelope
(artwork 23) includes the accepted reflections, social ledger and public work and council ledgers. Reopening the
saver starts from that history without playing old decisions again.

## Policy decisions

A council receipt uses a 6,144-byte ceiling, namespace-qualified motion number, revision and ordered choices. Optional field `g` is a closed public concern. Optional field `u` holds bounded summaries of the current rule and the alternative paths. The receiver checks the menu and rule identities against its own copy. A row can identify an amendment and carry outcomes and stress totals at 3, 7, 14 and 30 days for up to eight paths. A current proposal and a revision can share a policy name. Their conditions must match in order. The deciding household’s private margin stays off the receipt. No screen repeats the rollouts or model call. A late or duplicate council receipt fails closed. The disposition of the vote comes from the typed choice alone. No forecast can approve a payment.

An optional seventh telemetry field names the current task. The five values are resident, community, forecast, evaluation and memory. It disappears between requests. An older six-field sample still decodes without a task. An optional eighth field carries the most recently completed policy comparison count, capped at 33,554,432. With no current task the seventh field stays empty. During research the ninth through eleventh fields carry a bounded phase index, the horizon (0 or 30) and matching archive count (0–12). Empty task and comparison fields preserve positions. Timing never enters the save.

## Delivering an accepted decision

The companion samples the newest accepted record after advancing on each
eligible pulse. This relies on the owner accepting at most one new record
between two pulses. Keep that limit if the inference schedule changes,
or change the handoff to carry a bounded batch.

The Stage 23 channel uses `com.rob-linton.stillwick.stage23.scene.v3`
followed by the message kind. The acknowledgement has the form
`ticket.pulse[.decision][.rRECORD]`. A regular appointment and a reflection
can travel together. `RECORD` is standard Base64 of a sorted-key JSON
`CognitionRecord` with unescaped slashes, limited to 6,144 bytes before
encoding. The entire message fits in 8,272 UTF-8 bytes. The decoder checks
the allowed fields and values by validating and re-encoding the record.
The payload includes the village ID, resident IDs, tick, model and compact
choice and evidence references. Key `d` identifies the original agreement
for negotiations or the project number for a civic decision or motion number for a council ballot. The kind
distinguishes the two number spaces. Key `c` records the ordered alternatives.
Civic and council decisions also require `r`, the proposal revision before the vote.
The receiver checks the exact menu, identity, slot and revision. No civic
quote, private brief or stress grid enters the packet. Replaying the
answer updates the local projection once. A stale or duplicate answer
cannot authorise a contribution or a shift.
The owner can issue up to three decisions per half hour. They belong to
different residents and are separated by at least 121 ticks within that slot.
Each acceptance requires another pulse and a newly evaluated menu. An optional public sentence uses key
`q` and at most 180 UTF-8 bytes. Keep prompts and private drafts out of it.
Readers reapply the typed decision and derive the same arrangement without
interpreting the words. The owner reserves two seconds for clock drift
and a further half second for the next owner sample before a new slot.

The publisher encodes a new record once and caches the exact confirmation
until the next pulse or release. The reader must receive the current
confirmation before sending another pulse. After the first handshake it
can ask once for a missing reply on an existing host callback. A repeat
neither advances the village clock nor extends the original 1.8-second
deadline. Expiry ends the lease. A new request gets a fresh snapshot.

The saver checks the ticket, outstanding pulse, village and increasing
record tick. The agent can hold a record until its local clock reaches
that tick. It tolerates a lead or lag of at most two seconds and checks
the decision against village state before applying it. This adds no
timer, background polling, per-screen inference or saver writes.

## Display telemetry

The optional performance message can end in
`.cPENDING_RUNS_PERCENT_AGE_SUBJECT_STATUS`. Age is empty until available.
The last two fields are Base64 of public UTF-8 labels, each limited to
80 bytes before encoding. `CognitionTelemetry.valid` defines the numeric
and text bounds. This message cannot renew a lease or apply a decision.
Hiding the meter or dropping a performance sample leaves delivery of
accepted records unchanged.

## Run the isolated relay check

From the checkout root on an Apple silicon Mac with the project toolchain,
use a logged-in session for distributed notifications. The test creates
its own temporary scene and random channels. It needs no installed app,
village save or model.

```sh
mkdir -p Build/Stage17/Wire
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library -whole-module-optimization -O \
  Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift Mac/Village/*.swift Mac/Village/Generations/*.swift \
  Mac/Transport/*.swift Mac/Tests/Stage17/ReflectionRelay.swift -o Build/Stage17/Wire/ReflectionRelay &&
Build/Stage17/Wire/ReflectionRelay
```

The test drops a confirmation, forwards it under the wrong ticket and
duplicates the requested repeat. It expects exactly one invitation and
one applied reflection with the meter off. It also checks malformed
packets, clock drift and a fresh presentation with telemetry enabled.
