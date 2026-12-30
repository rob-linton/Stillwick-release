import AppKit
import AVFoundation

extension LivePlayback {
    /// A single missed confirmation must not restart either player, claim
    /// another scene, pay for a repeated pulse or hide a second delivery.
    static func testRecoveredReply() async throws {
        let trial = ProjectionTrial()
        defer { trial.close() }
        trial.inaccessible = false
        var seed = trial.state
        let receipts = seed.advance(seed.schedule.take - 156, streets: .east)
        guard seed.goods.forge == 0 else { throw Failure("Delivery already received") }
        try VillageLedger(directory: trial.root).commit(seed, events: receipts)
        let relay = ReplyRelay(saver: trial.channel, omit: 3)
        let owner = VillageRuntime { nil }
        try owner.activate(support: trial.root, channel: relay.app, streets: .east) {
            $0 == .east && PowerPolicy.permitsMotion
        }
        defer { owner.close() }
        var starts = 0
        let render = trial.runtime.changed
        trial.runtime.changed = { starts += 1; render?() }
        let ticket = try await trial.connected()
        let players = trial.views.compactMap { $0.video.player }
        let initial = players.map { $0.currentTime() }
        func uninterrupted() -> Bool {
            players.count == 2 && trial.requests.count == 1 && starts == 1 &&
                trial.runtime.playing && owner.reserved && owner.failure == nil &&
                zip(trial.views, players).allSatisfy { view, player in
                    view.video.player === player && player.rate == 1 && player.isMuted
                }
        }
        try await wait("Missing renewal before loss") {
            trial.runtime.renew()
            return trial.acknowledgements == [ticket, ticket]
        }
        try await wait("Expected the third reply to be lost") {
            trial.runtime.renew()
            return relay.withheld != nil
        }
        guard let late = relay.withheld, late.ticket == ticket, uninterrupted() else {
            throw Failure("Wrong initial ticket or queue")
        }
        let accepted = owner.state
        try await Task.sleep(for: .milliseconds(500))
        // Both screens give permission again. Only one can ask for the reply.
        trial.runtime.renew()
        trial.runtime.renew()
        try await wait("Recovery or safe timeout") {
            trial.acknowledgements.count >= 3 || !trial.runtime.playing
        }
        guard uninterrupted(), trial.acknowledgements == [ticket, ticket, ticket],
              relay.repeatRequests.count == 1, relay.repeatRequests[0].ticket == ticket,
              relay.repeatRequests[0].number == 3, relay.repeats == 1,
              owner.state == accepted, accepted.goods.forge == 0 else {
            throw Failure("One missed confirmation interrupted the pair or paid twice")
        }
        try await wait("New progress after a lost reply") {
            trial.runtime.renew()
            return relay.acknowledgements == 4 && trial.acknowledgements.count == 4 &&
                owner.state.elapsed > accepted.elapsed
        }
        // Deliver the late original after a newer confirmation. Keep both
        // displays quiet on the wire until we know it reached the reader.
        let current = owner.state
        trial.signals.send(.ack, late.ticket, number: late.number)
        try await wait("Late confirmation did not arrive") { trial.acknowledgements.count == 5 }
        guard owner.state == current, uninterrupted(), relay.acknowledgements == 4 else {
            throw Failure("Stale confirmation disturbed the next renewal")
        }
        let renewal = trial.renewals()
        defer { renewal.cancel() }
        try await wait("Both players failed to reach the pickup after recovery") {
            owner.state.goods.forge == 4 && trial.runtime.state.goods.forge == 4
        }
        guard uninterrupted(), zip(players, initial).allSatisfy({ $0.currentTime() > $1 }),
              trial.acknowledgements.allSatisfy({ $0 == ticket }),
              relay.repeatRequests.count == 1, relay.repeats == 1 else {
            throw Failure("A late reply replaced or interrupted a queue")
        }
        trial.session.settle(removing: trial.views)
        try await trial.ended(0)
        try await wait("Missing paired finish") { !owner.reserved && relay.endings == [.finish] }
        owner.close()
        var expected = seed
        let end = owner.state
        expected.advance(end.elapsed - seed.elapsed, streets: .east)
        guard end == expected, end.goods.forge == 4,
              try VillageLedger(directory: trial.root).restore() == end else {
            throw Failure("Missing or duplicated saved delivery after recovery")
        }
        print("Recovered one lost reply without extra time at", accepted.elapsed,
              "same paired queues and one delivery at", end.elapsed)
    }
}
