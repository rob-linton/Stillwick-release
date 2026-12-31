import Foundation

/// Reproducible policy inputs, independent of the language worker and
/// without access to the installed village.
@main
enum NegotiationTests {
    static let streets = District([.market, .east, .west])
    static let half = NeighbourShift.midpoint

    static func main() throws {
        try migration()
        var state = VillageState(seed: 71, streets: streets)
        state.useStage19Policy()
        state.setPace(.generations)
        let days = CommandLine.arguments.contains("--long") ? 160 : 12
        var seen = [CognitionStance: Int]()
        var peak = 0, reshaped = 0, paid = 0, free = 0, withdrawn = 0, greetings = 0
        var blocks = [MeetingBlock: Int]()
        var checkedGreeting = false, checkedUnplug = false
        var change = 0
        for slot in 0..<(days * 48) {
            check(state)
            for event in state.social.events where event.tick == state.elapsed {
                if let reason = event.blocker { blocks[reason, default: 0] += 1 }
                if event.status == .scheduled { payment(event, in: state) }
                if event.status == .kept, event.terms != nil {
                    reshaped += 1
                    let story = state.stories.history.last!
                    precondition(story.kind == event.activity)
                    if event.shortened {
                        precondition(event.kind != .share && story.kind == .wave)
                        precondition(!state.homes.transfers.contains { $0.kind == .gift && $0.tick == event.tick })
                        greetings += 1
                    }
                    precondition(story.tick == event.tick && story.cast == [event.helper ?? event.actor, event.partner])
                    precondition(event.street == nil || event.street == story.street)
                    if let helper = event.helper {
                        let gifts = state.homes.transfers.filter { $0.kind == .gift && $0.tick == event.tick }
                        precondition(gifts.count == 1 && gifts[0].from == helper && gifts[0].sponsor == event.actor)
                        precondition(gifts[0].to == event.partner && gifts[0].coins == event.fee)
                        precondition(state.familyScene.first?.people.map(\.id) == story.cast)
                        if event.fee == 0 { free += 1 } else { paid += 1 }
                    }
                }
            }
            for _ in 0..<CognitionRecord.maximumPerSlot {
                guard let candidate = CognitionOpportunity.candidates(in: state).first else { break }
                let choice: Int
                if candidate.kind == .negotiation {
                    refusal(candidate, in: state)
                    if !checkedGreeting { checkedGreeting = greeting(candidate, in: state) }
                    let menu = state.social.negotiation(for: candidate.actor, in: state)!
                    let preferred: CognitionStance
                    if menu.choices.contains(.delegate) { preferred = .delegate }
                    else if menu.choices.contains(.requestFee) { preferred = paid <= free ? .requestFee : .acceptTask }
                    else if menu.choices.contains(.shorten) {
                        preferred = [.reschedule, .relocate, .withdraw, .wait, .shorten][change % 5]
                        change += 1
                    } else { preferred = menu.choices[0] }
                    choice = menu.choices.firstIndex(of: preferred) ?? 0
                    if seen[menu.choices[choice]] == nil { print("First", menu.choices[choice], state.elapsed, candidate.actor) }
                } else if candidate.kind == .initiative || candidate.kind == .exchange {
                    choice = candidate.options.firstIndex(of: CognitionStance.offer.phrase) ?? 0
                } else { choice = 0 }
                let row = candidate.makeRecord(in: state, choice: choice, aim: .support, model: "Qwen3 14B")!
                let before = state
                if row.kind == .negotiation {
                    var wrong = row
                    wrong.agreement = row.agreement! + 1
                    precondition(!state.applyReflection(wrong) && before == state)
                    seen[row.stance, default: 0] += 1
                }
                precondition(state.applyReflection(row))
                precondition(!state.applyReflection(row))
                if row.kind == .negotiation {
                    precondition(state.homes == before.homes)
                    let turn = state.social.turns.last!
                    precondition(turn.matches(row))
                    if !checkedUnplug { checkedUnplug = hideStreet(turn, in: state) }
                    if row.stance == .withdraw && turn.helper == nil { withdrawn += 1 }
                    var corrupt = state.social
                    corrupt.turns.removeLast()
                    precondition(!corrupt.valid(in: state))
                }
                check(state)
                var delayed = before
                delayed.advance(120, streets: streets)
                state.advance(120, streets: streets)
                precondition(delayed.applyReflection(row) && delayed == state, "Different delayed outcome at \(slot)")
                state.advance(1, streets: streets)
            }
            let rest = (slot + 1) * half - state.elapsed
            precondition(rest > 0)
            state.advance(rest, streets: streets)
            if slot % 48 == 47 {
                let bytes = try JSONEncoder().encode(state)
                peak = max(peak, bytes.count)
                let copy = try JSONDecoder().decode(VillageState.self, from: bytes)
                precondition(copy == state && bytes.count <= VillageState.byteLimit)
            }
        }
        print("Choices", seen, "Blocks", blocks)
        print("Changed and kept", reshaped, "greeted", greetings, "sponsored", paid, "volunteered", free,
              "withdrawn", withdrawn, "peak", peak)
        precondition(reshaped > 0 && withdrawn > 0 && seen[.forgive] != nil)
        precondition(checkedGreeting && checkedUnplug)
        precondition(seen[.delegate] != nil && seen[.requestFee] != nil && seen[.relocate] != nil)
        if days > 12 { precondition(free > 0 && paid > 0 && greetings > 0) }
    }

    static func check(_ state: VillageState) {
        guard !state.valid else { return }
        print("Failure", state.elapsed, "social", state.social.valid(in: state), "promises", state.social.validPromises(in: state),
              "talks", state.social.validNegotiations(in: state), "stories", state.stories.valid(in: state),
              "learning", state.social.learning.valid(in: state), "rows", CognitionRecord.validHistory(in: state))
        print("Post", state.post.valid(state), "places", state.places.valid(state), "life", state.life.valid(state.neighbourhood,
              at: state.date, priorShift: state.post.priorShift == state.elapsed / NeighbourShift.duration),
              "outlook", state.outlook.valid(in: state), "homes", state.homes.valid(lineage: state.lineage,
              tick: state.elapsed, marketMeals: state.neighbourhood.market.homes.meals))
        print("Events", state.social.events.suffix(3), "Turns", state.social.turns.suffix(5), "Reflections", state.reflections.suffix(2))
        fatalError("invalid state")
    }
}
