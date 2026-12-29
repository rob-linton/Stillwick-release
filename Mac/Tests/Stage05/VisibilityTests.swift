import Foundation

/// Simulate exposed panels directly. No display, animation clock or disk
/// state is needed to test which street receives the next visit.
@main
struct VisibilityTests {
    static let layouts: [[StreetPanel]] = [
        [.market], [.market, .east], [.market, .west], [.west, .market, .east],
        [], [.east], [.west], [.west, .east]
    ]

    static func checkRoute(_ state: VillageState, visible: District) {
        let plan = state.schedule, job = state.job
        precondition(state.valid)
        precondition(visible.visible.contains(job.visit) && visible.visible.contains(job.smith),
                     "Scheduled a new trip to a hidden street")
        precondition(plan.smithAway.isEmpty == (job.smith == .market))
        precondition(plan.smithAway.upperBound <= plan.end)
        for (street, action) in [(Visit.east, Activity.east), (.west, .west)] {
            let walks = plan.spans.filter { $0.action == action }
            precondition(walks.count == (job.visit == street ? 1 : 0))
            if street == .east, job.smith == .east, let walk = walks.first {
                precondition(!(walk.begin..<walk.end).overlaps(plan.smithAway),
                             "Two pedestrians on the narrow East walk")
            }
        }
    }

    static func rounds(_ streets: District, seed: UInt64) {
        var state = VillageState(seed: seed, streets: streets)
        let wings = Set(streets.visible).subtracting([.market])
        var apprentice = Set<Visit>(), smith = Set<Visit>()
        var simultaneous = false
        for _ in 0..<8 {
            checkRoute(state, visible: streets)
            let plan = state.schedule, job = state.job
            if job.visit != .market { apprentice.insert(job.visit) }
            if !plan.smithAway.isEmpty {
                var visitor = state
                visitor.advance(plan.smithAway.lowerBound, streets: streets)
                precondition(Workshop.action(visitor).clip == "vacant")
                smith.insert(job.smith)
            }
            if wings.count == 2 {
                precondition(Set([job.smith, job.visit]) == wings)
                let walk = plan.spans.first { $0.action == .east || $0.action == .west }!
                if (walk.begin..<walk.end).overlaps(plan.smithAway) { simultaneous = true }
            }
            state.advance(plan.end, streets: streets)
            precondition(state.phase == 0 && state.goods.forge == 4 * state.round)
        }
        precondition(apprentice == wings && smith == wings)
        precondition(wings.count < 2 || simultaneous, "Never saw both wings occupied together")
    }

    /// A saver can get its windows in any order. Successive joins may
    /// alter destinations, but must preserve the in-progress tray transfer.
    static func joins() throws {
        var original = VillageState(seed: 20, streets: .east)
        original.advance(original.schedule.offer, streets: .east)
        let bytes = try JSONEncoder().encode(original)
        for first in StreetPanel.allCases {
            for second in StreetPanel.allCases where first != second {
                let restored = try JSONDecoder().decode(VillageState.self, from: bytes)
                var projection = VillageAgent(restored, streets: .east)
                for panels in [[first], [first, second], StreetPanel.allCases] {
                    let visible = District(panels)
                    projection.start(20, streets: visible)
                    precondition(projection.streets == visible)
                    checkRoute(projection.state, visible: visible)
                    let before = projection.state
                    projection.start(20, streets: visible)
                    precondition(projection.state == before && before.goods == original.goods)
                    precondition(before.elapsed == original.elapsed && before.schedule.take == original.schedule.take)
                    precondition(before.village == original.village && before.job.seed == original.job.seed)
                }
                precondition(projection.state.job.visit != projection.state.job.smith)
                projection.update(20.5, pausing: true)
                projection.start(5_000, streets: District([.market]))
                checkRoute(projection.state, visible: District([.market]))
                precondition(projection.state.elapsed == original.elapsed + 30)
            }
        }
    }

    static func unplug(_ street: Visit, smith: Bool) {
        let original = District([.market, street.panel])
        let remaining = District([.market])
        var state = VillageState(seed: 33, streets: original)
        let plan = state.schedule
        let span = plan.spans.first { $0.action == .east || $0.action == .west }!
        let crossing = smith ? plan.smithAway : span.begin..<span.end
        var receipts = state.advance(crossing.lowerBound + crossing.count / 2, streets: original)
        let before = state
        state.redirect(remaining)
        precondition(state.valid && state.elapsed == before.elapsed && state.goods == before.goods)
        if smith {
            precondition(state.job.smith == street && state.schedule.smithAway == crossing)
            precondition(Workshop.action(state) == Workshop.action(before))
            if span.begin > state.phase { precondition(state.job.visit == .market) }
        } else {
            precondition(state.job.visit == street && state.schedule.activity(at: state.phase) == span)
            if plan.smithAway.lowerBound > state.phase + 90 {
                precondition(state.schedule.smithAway.isEmpty, "Smith left for a disconnected wing")
            }
        }
        receipts += state.advance(state.schedule.end - state.phase, streets: remaining)
        precondition(receipts.map(\.event) == [.offered, .received, .packed])
        precondition(state.round == 1 && state.goods.forge == 4 && state.phase == 0)
        checkRoute(state, visible: remaining)
    }

    static func stock() {
        var state = VillageState(seed: 7, streets: .west)
        let visible = layouts.filter { !$0.isEmpty }.map { District($0) }
        for round in 0..<24 {
            var events = [Receipt]()
            let milestones = [0, state.schedule.offer, state.schedule.take, state.schedule.departure - 1]
            for (index, tick) in milestones.enumerated() {
                let streets = visible[(round + index) % visible.count]
                events += state.advance(tick - state.phase, streets: streets)
                let goods = state.goods
                state.redirect(streets)
                checkRoute(state, visible: streets)
                precondition(state.goods == goods)
            }
            events += state.advance(state.schedule.end - state.phase, streets: .east)
            precondition(events.map(\.event) == [.offered, .received, .packed])
            precondition(events.allSatisfy { $0.round == round })
            precondition(state.round == round + 1 && state.valid && state.goods.balanced)
            precondition(state.goods.forge == state.round * 4 && state.goods.basket == 4)
        }
    }

    static func main() throws {
        let laptop = CGRect(x: 0, y: 0, width: 1728, height: 1117)
        let wide = CGRect(x: 1728, y: 0, width: 3440, height: 1440)
        let left = wide.offsetBy(dx: -5168, dy: 80)
        precondition(District(StreetPanel.layout([laptop, wide])) == .east)
        precondition(District(StreetPanel.layout([laptop, left])) == .west)
        precondition(District(StreetPanel.layout([wide, left, laptop])) == [.east, .west])
        for (bits, panels) in layouts.enumerated() {
            let streets = District(panels)
            precondition(streets.rawValue == bits && Set(streets.visible.map(\.panel)) == Set(panels))
            precondition(District(panels + panels) == streets)
            if bits == 4 {
                let state = VillageState(seed: 1, streets: .west)
                var idle = VillageAgent(state, streets: .west)
                idle.start(1, streets: streets)
                idle.update(2)
                precondition(!idle.clock.living && idle.state == state)
            } else {
                for seed: UInt64 in [0, 1, 71, .max] { rounds(streets, seed: seed) }
            }
        }
        try joins()
        stock()
        for street in [Visit.west, .east] {
            unplug(street, smith: true)
            unplug(street, smith: false)
        }
        print("Visibility, both residents on each wing, East spacing, joins, unplug and stock passed")
    }
}
