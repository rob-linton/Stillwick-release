import Foundation

/// Every time is expressed in admitted ticks. A new session always
/// establishes a fresh monotonic origin, even after a crash or reboot.
struct VillageState: Codable, Equatable {
    let schema: Int
    let village: UUID
    let seed: UInt64
    private(set) var elapsed = 0
    private(set) var round = 0
    private(set) var phase = 0
    private(set) var job: Errand
    private(set) var goods = Inventory()
    var date: VillageDate { VillageDate(ticks: elapsed) }
    var schedule: Schedule { Schedule(job) }

    init(seed: UInt64, streets: District, id: UUID = UUID()) {
        schema = 1
        village = id
        self.seed = seed
        job = Errand(number: 0, previous: .market, available: streets, seed: seed)
    }

    var valid: Bool {
        guard schema == 1, job.valid, goods.balanced, (0...100_000_000).contains(round),
              (0...1_000_000_000_000).contains(elapsed), elapsed >= phase else { return false }
        let plan = schedule
        return (0..<plan.end).contains(phase)
            && goods.stool == ((plan.offer..<plan.take).contains(phase) ? 4 : 0)
            && goods.basket == ((plan.offer..<plan.refill).contains(phase) ? 0 : 4)
            && goods.forge == (round + (phase >= plan.take ? 1 : 0)) * 4
    }

    mutating func redirect(_ streets: District) {
        job.redirect(streets, phase: phase)
    }

    /// Work is proportional to decisions crossed, independent of frame rate.
    /// The caller commits both the new state and any receipts together.
    @discardableResult
    mutating func advance(_ ticks: Int, streets: District) -> [Receipt] {
        var left = ticks
        var events = [Receipt]()
        while left > 0 {
            let plan = schedule
            let next = min(plan.end, phase + left)
            func passed(_ time: Int) -> Bool { phase < time && time <= next }
            for (time, event) in [(plan.offer, BreadEvent.offered), (plan.take, .received), (plan.refill, .packed)] {
                if passed(time) {
                    goods.transfer(event)
                    events.append(Receipt(round: round, event: event, tick: elapsed - phase + time))
                }
            }
            left -= next - phase
            elapsed += next - phase
            phase = next
            if phase == plan.end {
                round += 1
                phase = 0
                job = Errand(number: round, previous: job.visit, available: streets, seed: job.seed)
            }
        }
        return events
    }
}
