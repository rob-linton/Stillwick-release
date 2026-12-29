import Foundation

/// Probe one tick either side of each decision. Each branch changes the
/// display set without seeking the village or touching a real save.
@main
struct ChangingStreetsTests {
    static let layouts: [District] = [[], .east, .west, [.east, .west],
        [.marketHidden, .east], [.marketHidden, .west], [.marketHidden, .east, .west]]

    static func check(_ before: VillageState, to streets: District) {
        let plan = before.schedule, now = before.phase
        var owner = VillageAgent(before, streets: streets)
        owner.start(10, streets: streets)
        let changed = owner.state, next = changed.schedule
        precondition(changed.valid && changed.goods == before.goods && changed.elapsed == before.elapsed)
        precondition(next.offer == plan.offer && next.take == plan.take && next.departure == plan.departure)
        precondition(next.activity(at: now) == plan.activity(at: now))
        let gesture = Workshop.action(changed)
        precondition(gesture.start <= now && now < gesture.end)
        precondition((gesture.clip == "vacant") == next.smithAway.contains(now))
        if now < plan.departure {
            precondition(streets.visible.contains(changed.job.visit) && streets.visible.contains(changed.job.smith))
        }
        if !plan.smithAway.isEmpty && (plan.smithAway.lowerBound - 90..<plan.smithAway.upperBound + 90).contains(now) {
            precondition(changed.job.smith == before.job.smith && next.smithAway == plan.smithAway)
            precondition(gesture == Workshop.action(before))
        }
        if changed.job.smith == .east, let walk = next.spans.first(where: { $0.action == .east }) {
            precondition(!(walk.begin..<walk.end).overlaps(next.smithAway))
        }
        // A duplicate start and a long pause cannot credit another tick.
        owner.start(10, streets: streets)
        precondition(owner.state == changed)
        let receipts = owner.update(10.02, pausing: true)
        var expected = changed
        let transfers = expected.advance(1, streets: streets)
        precondition(receipts == transfers && owner.state == expected && owner.state.valid)
        let idle = owner.update(50_000)
        precondition(idle.isEmpty && owner.state == expected)
    }

    static func boundaries() -> Int {
        var count = 0
        for layout in layouts {
            var start = VillageState(seed: 1, streets: layout)
            // First the bridge, then the short return.
            for _ in 0..<2 {
                let p = start.schedule, away = p.smithAway
                let edges = [p.offer, p.take, p.departure, away.lowerBound - 90, away.lowerBound,
                             away.upperBound, away.upperBound + 90, p.counterTurn, p.refill, p.end]
                let probes = Set(edges.flatMap { [$0 - 1, $0, $0 + 1] })
                for tick in probes.sorted() where (0..<p.end).contains(tick) {
                    var instant = start
                    instant.advance(tick, streets: layout)
                    for target in layouts {
                        check(instant, to: target)
                        count += 1
                    }
                }
                let receipts = start.advance(p.end, streets: layout)
                precondition(receipts.map(\.event) == [.offered, .received, .packed])
            }
        }
        return count
    }

    /// A brief occlusion should only cancel the pending walk for as long
    /// as its street is hidden. The other walker has already departed.
    static func reconnect(_ wing: StreetPanel) throws -> Bool {
        let layout = District([.market, wing])
        var state = VillageState(seed: 1, streets: layout)
        let plan = state.schedule
        let departure = wing == .east ? plan.smithAway.lowerBound - 90 : plan.counterTurn
        var receipts = state.advance(departure - 15, streets: layout)
        state.redirect([])
        precondition(wing == .east ? state.schedule.smithAway.isEmpty : state.job.visit == .market)
        receipts += state.advance(14, streets: [])
        let stored = try JSONEncoder().encode(state)
        let restored = try JSONDecoder().decode(VillageState.self, from: stored)
        let onlyWing = District([wing])
        var owner = VillageAgent(restored, streets: onlyWing)
        owner.start(100, streets: onlyWing)
        receipts += owner.update(100.02)
        let joined = owner.state
        precondition(joined.phase == departure && joined.valid)
        let booked = wing == .east ? Workshop.action(joined).clip == "depart" :
            joined.schedule.activity(at: departure).action == .west
        var end = joined
        receipts += end.advance(end.schedule.end - end.phase, streets: onlyWing)
        precondition(receipts.map(\.event) == [.offered, .received, .packed] && end.goods.forge == 4)
        if !booked { print(wing, "returned at", departure - 1, "but lost departure", departure) }
        return booked
    }

    static func main() throws {
        print(boundaries(), "layout and clock boundary checks passed")
        let smith = try reconnect(.east), apprentice = try reconnect(.west)
        var state = VillageState(seed: 1, streets: .east)
        state.advance(state.schedule.smithAway.lowerBound - 91, streets: .east)
        let before = Workshop.action(state)
        state.redirect([])
        let after = Workshop.action(state)
        let smooth = before.clip == after.clip && before.start == after.start
        if !smooth { print("Forge action jumped at", state.phase, "from", before, "to", after) }
        guard smith && apprentice && smooth else { exit(1) }
        print("Pending East and West walks restored without interrupting the smith")
    }
}
