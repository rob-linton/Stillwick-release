import Foundation

extension VillageLedger {
    /// Each completed round has exactly three receipts. The phase fixes
    /// how many of the current round's transfers have already happened.
    struct Checkpoint {
        private static let order: [BreadEvent] = [.offered, .received, .packed]
        let state: VillageState
        let bytes: Data
        let origin, count: Int
        private let times: [Int]
        private let previousRefill: Int

        init(_ state: VillageState, bytes: Data) throws {
            guard state.valid, (1...VillageState.byteLimit).contains(bytes.count) else { throw Failure.invalid }
            self.state = state
            self.bytes = bytes
            let plan = state.schedule
            origin = state.elapsed - state.phase
            previousRefill = origin - (plan.end - plan.refill)
            times = [plan.offer, plan.take, plan.refill]
            count = state.round * 3 + times.filter { $0 <= state.phase }.count
            let initial = Inventory()
            let batches = 1 + (count / 3) * initial.basket / initial.baked
            guard (state.round == 0 ? origin == 0 : previousRefill > 0),
                  state.goods.baked == batches * initial.baked else { throw Failure.invalid }
        }

        func check(_ item: Receipt, at index: Int) throws {
            guard (0..<count).contains(index), item.round == index / 3,
                  item.event == Self.order[index % 3], item.tick > 0, item.tick <= state.elapsed
            else { throw Failure.invalid }
            if item.round == state.round {
                guard item.tick == origin + times[index % 3] else { throw Failure.invalid }
            } else if item.round == state.round - 1 && item.event == .packed {
                // The last walk home has the same length on every route.
                guard item.tick == previousRefill else { throw Failure.invalid }
            }
        }

        // Presentation changes can redirect an outing. They cannot move
        // an offer, pickup or refill that has already reached the journal.
        func checkAdvance(from previous: Checkpoint) throws {
            let last = previous.state
            guard state.village == last.village, state.seed == last.seed,
                  state.elapsed > last.elapsed, state.round >= last.round else { throw Failure.stale }
            if state.round == last.round {
                let completed = previous.count - last.round * 3
                guard origin == previous.origin, state.job.seed == last.job.seed,
                      times.starts(with: previous.times.prefix(completed)) else { throw Failure.stale }
            }
            // A previously journalled refill fixes the start of the next round.
            if state.round == last.round + 1 && previous.count == state.round * 3 {
                guard origin == previous.origin + last.schedule.end else { throw Failure.stale }
            }
        }

        var pendingOffer: Int? { count % 3 == 1 ? origin + times[0] : nil }

        /// Finished rounds no longer carry a schedule. The delay between
        /// the offer and pickup is still constrained by the smith's gesture.
        static func checkPickup(offered: Int?, received: Int) throws {
            guard let offered, received > offered,
                  Errand.pickupWait.contains(received - offered - Schedule.reach)
            else { throw Failure.invalid }
        }
    }
}
