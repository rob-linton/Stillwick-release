import Foundation

@main
struct EngineTests {
    static let both: District = [.west,.east]

    static func pickupHandoff() {
        var state = VillageState(seed: 73, streets: .east)
        state.advance(state.schedule.take - 1, streets: .east)
        var owner = VillageAgent(state, streets: .east)
        owner.start(1, streets: .east)
        owner.update(1.01, pausing: true) // Pause after 0.6 tick.
        precondition(owner.state == state && state.goods.stool == 4)

        var saver = VillageAgent(owner.state, streets: .east)
        owner.start(20, streets: .east)
        saver.start(20, streets: .east)
        var receipts = [Receipt]()
        for (now, ticks) in [(20.01, 0), (20.02, 1), (20.5, 30)] {
            let updates = owner.update(now)
            let projected = saver.update(now)
            precondition(owner.state == saver.state && updates == projected)
            precondition(owner.state.elapsed == state.elapsed + ticks)
            receipts += updates
        }
        precondition(receipts.map(\.event) == [.received] && owner.state.goods.forge == 4)
    }

    static func main() throws {
        pickupHandoff()
        var state = VillageState(seed: 71, streets: both)
        let id = state.village
        var host = VillageAgent(state, streets: both)
        host.start(1, streets: both)
        host.start(1.5, streets: both)
        host.update(2)
        host.update(2)
        precondition(host.state.elapsed == 60)
        host.update(2000)
        host.update(2000.5, pausing: true)
        host.update(2002)
        precondition(host.state.elapsed == 90 && !host.clock.living)
        host.start(900000, streets: both)
        host.update(900000.5, pausing: true)
        precondition(host.state.elapsed == 120 && host.state.date.minute == 4)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: url) }
        var ledger: VillageLedger? = try VillageLedger(directory: url)
        do {
            _ = try VillageLedger(directory: url)
            preconditionFailure("Second writer acquired the lease")
        } catch VillageLedger.Failure.busy {}
        try ledger!.commit(state, events: [])
        let first = state.schedule
        var receipts = [Receipt]()
        for tick in [first.offer - 1,first.offer,first.take - 1,first.take,first.refill,first.end] {
            let events = state.advance(tick-state.elapsed, streets: both)
            receipts += events
            try ledger!.commit(state, events: events)
            try ledger!.commit(state, events: events)
            ledger = nil
            ledger = try VillageLedger(directory: url)
            let saved = try ledger!.restore()
            precondition(saved == state && state.valid)
        }
        precondition(receipts.map(\.event) == [.offered,.received,.packed])
        let before = state
        state.advance(1, streets: both)
        do {
            try ledger!.commit(state, events: receipts)
            preconditionFailure("Duplicate transfer")
        } catch VillageLedger.Failure.sqlite {}
        let recovered = try ledger!.restore()
        precondition(recovered == before)
        print("One writer, atomic pickup, restart, duplicate rejection, sleep and no catch-up passed")

        var paths = Set<Visit>()
        for layout: District in [[],.west,.east,both] {
            var live = VillageState(seed: 12, streets: layout, id: id)
            var direct = live
            // Include three full days now that the workshop closes overnight.
            let threeDays = 3 * 24 * NeighbourShift.duration
            direct.advance(threeDays, streets: layout)
            var actions = Set<Activity>()
            while live.elapsed < threeDays {
                let plan = live.schedule
                let task = plan.activity(at: live.phase)
                actions.insert(task.action)
                paths.insert(live.job.visit)
                let smith = Workshop.action(live)
                precondition(smith.start <= live.phase && smith.end > live.phase)
                precondition(live.valid)
                if live.phase == plan.take { precondition(smith.clip == "receive" && smith.start + 60 == live.phase) }
                let step = min(17, threeDays-live.elapsed)
                live.advance(step, streets: layout)
            }
            precondition(live == direct && live.goods.forge >= 32)
            precondition(actions.contains(.shortcut) && actions.contains(.climb))
            for (street,action) in [(District.east,Activity.east),(.west,.west)] {
                precondition(layout.contains(street) == actions.contains(action))
            }
            print("Three village days, wings",layout.rawValue,"deliveries",live.round,"activities",actions.count)
        }
        precondition(paths.count == 3)
        for lap in 0..<100 {
            let cat = Calico.actions(seed: 3, lap: lap)
            precondition(cat.last!.end == Calico.period && cat.last!.x == 315 && cat.last!.facing == 1)
            precondition(cat.contains { $0.clip == "startle" && $0.start == 450 })
            precondition(zip(cat,cat.dropFirst()).allSatisfy { $0.end == $1.start })
        }
        print("Calico sleep, splashes and paw travel passed")
    }
}
