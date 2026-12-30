import Foundation

/// Exercise the markets as well as the population model. Every appointment
/// passes through the same hour and settlement boundaries as a live scene.
@main
enum CalendarTests {
    static let hour = NeighbourShift.duration
    static let streets = District(StreetPanel.allCases)

    static func check(_ result: Bool, _ detail: String = "", line: Int = #line) {
        guard result else {
            FileHandle.standardError.write(Data("Calendar test failed at line \(line) \(detail)\n".utf8))
            exit(1)
        }
    }

    static func main() throws {
        let trials = CommandLine.arguments.contains("--all") ? 100 : 3
        var largest = 0, smallestTown = 24, largestTown = 0, observed = Set<FamilyOccasion>()
        var counterDrops = 0
        var calls = 0, days = 0, missed = [LifeKind:Int]()
        for seed in 1...trials {
            var state = VillageState(seed: UInt64(seed), streets: streets)
            let original = state
            state.setPace(.generations)
            var apprentice = false, handover = false, birthday = false
            var milestones = Set<Int>(), panels = Set<StreetPanel>()
            var deaths = Set<Int>(), services = Set<Int>()
            while state.lineage.day <= 72_000 {
                let village = state.lineage
                check(state.valid, "Invalid town \(seed), date \(village.day)")
                days += 1
                let size = village.people.count
                smallestTown = min(size, smallestTown)
                largestTown = max(size, largestTown)
                if days.isMultiple(of: 20) || !village.events.isEmpty {
                    let data = try JSONEncoder().encode(state)
                    check(data.count < VillageState.byteLimit)
                    largest = max(largest, data.count)
                }
                for event in village.events {
                    check(milestones.insert(event.id).inserted)
                    if event.kind == .death { deaths.insert(event.id) }
                    if event.kind == .funeral {
                        check(deaths.contains(event.cause!) && services.insert(event.cause!).inserted)
                    }
                    if event.kind == .lesson && event.subject == 7 && event.other == 2 { apprentice = true }
                    if event.kind == .succession && event.trade == .baker && event.subject == 7 {
                        check(apprentice && village.holder(.baker)?.appearance == 7 && event.amount >= Lineage.training)
                        handover = true
                    }
                }
                if village.day == 72_000 { break }
                if village.person(7)?.stage(on: village.day) == .adolescent { birthday = true }
                // Count each appearance only at the beginning of an hour.
                while state.lineage.day == village.day {
                    let scenes = state.familyScene
                    check(scenes.count <= 1)
                    if let scene = scenes.first {
                        calls += 1
                        panels.insert(scene.panel)
                        observed.insert(scene.occasion)
                        let actors = scene.people
                        check((1...5).contains(actors.count) && Set(actors.map(\.id)).count == actors.count)
                        for actor in actors {
                            check(state.life.available(actor, in: state.neighbourhood))
                        }
                        if scene.occasion == .wedding {
                            check(actors.count == 4 && actors[0].partner == actors[1].id)
                        }
                    }
                    if state.date.hour == 23 {
                        for event in village.events where !state.life.shown.contains(event.id) {
                            if event.kind != .death && event.kind != .departure {
                                let party = ([event.subject] + [event.other].compactMap { $0 } + event.witnesses)
                                let members = party.map { village.person($0)?.trade?.rawValue ?? "free" }
                                print("Unstaged", seed, event, members)
                            }
                            missed[event.kind, default: 0] += 1
                        }
                    }
                    let away = state.onDuty(.smith) == nil || state.onDuty(.apprentice) == nil
                    let receipts = state.advance(hour, streets: streets)
                    if away {
                        for receipt in receipts where receipt.event == .received && receipt.tick < state.elapsed {
                            counterDrops += 1
                            check(!state.neighbourhood.society.memories.events.contains {
                                $0.mark / 16 == receipt.tick && $0.owner == .apprentice && $0.other == .smith
                            }, "An absent worker remembered a handover")
                        }
                    }
                    let held = state.neighbourhood.bookings.reduce(0) {
                        $0 + ($1.waiting ? 0 : $1.call.payment?.price ?? 0)
                    }
                    check(state.goods.balanced && state.neighbourhood.market.valid(reserved: held))
                }
                check(state.lineage.day == village.nextMilestone)
            }
            check(milestones.count == state.lineage.lastEvent && deaths.count - services.count == state.lineage.mourning.count)
            check(panels.count == 3 && apprentice && birthday && handover, "Missing story \(seed)")
            check(original.life.pace == .villageLife && original.lineage.day == 0)
        }
        for kind in LifeKind.allCases where kind != .death && kind != .departure {
            check(missed[kind] == nil, "Missed \(kind) \(missed)")
        }
        check(observed.count == FamilyOccasion.allCases.count && counterDrops > 0)
        print(counterDrops, "unattended counter deliveries without false meeting memories")
        print(trials, "integrated 200-year villages,", days, "watched days,", calls, "gatherings, population",
              smallestTown, "to", largestTown, "peak snapshot", largest, "bytes. Unstaged events", missed)
    }
}
