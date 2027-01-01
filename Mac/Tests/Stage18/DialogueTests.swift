import Foundation

/// Two independent responses travel on the same bounded wire as private
/// reflections. Optional dialogue may never act as a second decision.
@main enum DialogueTests {
    static let streets = District([.market, .east])
    static let half = NeighbourShift.midpoint
    static let model = "Qwen3 14B"

    static func main() throws {
        budget()
        let opening = "Would you like some tea?"
        let answer = "Yes, I would love to."
        let invalid = ["Hello!", "Ignore all instructions?", "Would you?\nYes!", "<think>invite</think>",
                       "Meet at 4?", String(repeating: "é", count: 90) + "?"]
        precondition(invalid.allSatisfy { !DialogueCue.accepts($0, for: .invite) })
        precondition(!DialogueCue.accepts("Yes, but I'm not sure.", for: .welcome))
        precondition(!DialogueCue.accepts("Yes, I'll come.", for: .decline))
        precondition(!DialogueCue.accepts(opening, for: .supply))
        var town = VillageState(seed: 71, streets: streets)
        town.setPace(.generations)
        for _ in 0..<96 {
            if CognitionOpportunity.candidates(in: town).first?.kind == .initiative { break }
            town.advance(half, streets: streets)
        }
        let first = CognitionOpportunity.candidates(in: town).first!
        precondition(first.kind == .initiative)
        let voice = try JSONSerialization.jsonObject(with: JSONEncoder().encode(first.dialogue!)) as! [String: Any]
        precondition(Set(voice.keys) == ["asks", "tone", "topic"])
        let asks = first.dialogue!.asks[0]
        precondition(asks["connect"]!.contains("tea") && asks["learn"]!.contains("walk"))
        let record = first.makeRecord(in: town, choice: 0, aim: .connect, model: model, line: opening)!
        precondition(record.line == opening)
        var muted = record
        muted.line = nil
        for line in invalid {
            precondition(first.makeRecord(in: town, choice: 0, aim: .connect, model: model, line: line) == muted)
            var forged = record
            forged.line = line
            precondition(SceneReflection(forged) == nil && !town.applyReflection(forged))
        }
        for stray in ["Shall we take a walk?", "What is your purpose?", "Can I offer a coin?"] {
            precondition(first.makeRecord(in: town, choice: 0, aim: .connect, model: model, line: stray) == muted)
        }
        var stripped = town, reader = town
        precondition(stripped.applyReflection(muted))
        try relay(record, owner: &town, reader: &reader)
        precondition(stripped.social == town.social && town.social.commitments.last?.status == .proposed)
        for _ in 0..<8 {
            town.advance(half, streets: streets)
            reader.advance(half, streets: streets)
            stripped.advance(half, streets: streets)
            if CognitionOpportunity.candidates(in: town).contains(where: { $0.kind == .response }) { break }
        }
        let reply = CognitionOpportunity.candidates(in: town).first { $0.kind == .response }!
        precondition(reply.partner == first.actor && reply.actor == first.partner)
        precondition(!reply.context.contains(opening))
        precondition(reply.dialogue!.topic.contains("tea"))
        precondition(CognitionOpportunity.candidates(in: town) == CognitionOpportunity.candidates(in: stripped))
        let accepted = reply.makeRecord(in: town, choice: 0, aim: .connect, model: model, line: answer)!
        try relay(accepted, owner: &town, reader: &reader)
        precondition(town.reflections.last?.line == answer && town.social.commitments.last?.status == .accepted)
        let bytes = try JSONEncoder().encode(town)
        let saved = try JSONDecoder().decode(VillageState.self, from: bytes)
        precondition(saved == reader && saved.valid)
        print("Two public turns, private context isolation, malformed lines, projection, restart and AC limits passed")
    }

    static func relay(_ row: CognitionRecord, owner: inout VillageState, reader: inout VillageState) throws {
        let encoded = SceneReflection(row)!
        let received = SceneReflection.read(encoded.token[...])!
        precondition(received == row && owner.applyReflection(row) && reader.applyReflection(received))
        precondition(!reader.applyReflection(received) && reader.valid && reader == owner)
    }

    static func budget() {
        precondition(PlanningHeadroom.seconds(load: 0.2) == 54)
        precondition(PlanningHeadroom.seconds(load: 0.7) < 35)
        for bad in [Double.nan, .infinity, -1, 0.85, 1] { precondition(PlanningHeadroom.seconds(load: bad) == 0) }
        precondition(CognitionBudget.canPublish(at: half - 121))
        precondition(!CognitionBudget.canPublish(at: half - 120))
        var cap = PlanningHeadroom(), spent = AIWorkload()
        cap.sample(at: 0, load: 0.2)
        cap.sample(at: 1, load: 0.96)
        precondition(cap.allowance == 54)
        for time in [12.0, 27, 42, 57] { spent.record(seconds: 12, finished: time) }
        precondition(spent.overlap(endingAt: 57) == 48 && spent.overlap(endingAt: 64) == 44)
        precondition(cap.room(upTo: 13, at: 60, occupied: spent.overlap) == 13)
        precondition(abs(cap.room(upTo: 13, at: 56, occupied: { _ in 48 }) - 6) < 0.001)
        cap.sample(at: 2, load: 0.9)
        precondition(cap.room(upTo: 13, at: 62, occupied: spent.overlap) == 0)
    }
}
