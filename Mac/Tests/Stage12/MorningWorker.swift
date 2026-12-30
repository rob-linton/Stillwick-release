import Foundation

extension MorningTests {
    /// Hold a real decision past the worker boundary. An interruption
    /// leaves the first option to the timetable and cannot start a retry.
    static func admission() {
        var start = VillageState(seed: 71, streets: streets)
        start.advance(half, streets: streets)
        let request = GoalRequest(start)!
        precondition(GoalFeatures.rank([request.options[0], request.options[0]]) == nil)
        var fallback = start
        fallback.advance(half, streets: streets)
        precondition(fallback.post.goals.last?.learned == false)
        final class Permission { var allowed = true }
        for trial in 0...4 {
            let permission = Permission()
            permission.allowed = trial != 0
            let worker = TeaWorker(permitted: { permission.allowed })
            var agent = VillageAgent(start, streets: streets)
            agent.start(0, streets: streets)
            precondition(!worker.sample(&agent, now: 0) && worker.working == permission.allowed)
            if trial == 1 { worker.stop() }
            let end = Date(timeIntervalSinceNow: 4)
            while worker.working && Date() < end {
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
            }
            precondition(!worker.working)
            permission.allowed = trial != 2
            precondition(worker.sample(&agent, now: trial == 3 ? 2 : 0.3) == (trial == 4))
            precondition(worker.performance.count == (trial == 4 ? 1 : 0))
            precondition((worker.performance.lastText != nil) == (trial == 4))
            permission.allowed = true
            precondition(!worker.sample(&agent, now: 2.5) && !worker.working)
            var actual = agent.state
            actual.advance(half, streets: streets)
            if trial == 4 {
                precondition(actual.post.goals.last?.learned == true && actual.valid)
            } else { precondition(actual == fallback) }
        }
        print("Morning worker covered disabled, cancelled, revoked, late and accepted choices")
    }

    /// Isolate the visit from the household payroll so an extra transaction
    /// cannot pass unnoticed behind a matching credit.
    static func handover(_ state: VillageState) {
        guard let call = state.post.call, call.action == .visit, state.elapsed < call.tick,
              let goal = state.post.goals.first(where: { $0.id == call.goal }) else { return }
        var post = state.post, life = state.life, homes = state.homes, town = state.neighbourhood
        post.settle(call.tick, life: &life, homes: &homes, street: &town)
        precondition(post.goals.first { $0.id == goal.id }?.status == .fulfilled)
        let a = state.homes.account(for: goal.owner)!, b = homes.account(for: goal.owner)!
        precondition(b.coins == a.coins - goal.cost && b.expenses == a.expenses + goal.cost)
        precondition(homes.fund == state.homes.fund + goal.cost)
        let paid = homes
        post.settle(call.tick, life: &life, homes: &homes, street: &town)
        precondition(homes == paid)
    }
}
