import AppKit
import AVFoundation

extension LivePlayback {
    /// Both films are playing when a renewal reply is lost. Observe the
    /// market's decoded signal at zero player volume and let the reader,
    /// rather than an explicit stop, end both offscreen presentations.
    static func testInterruptedPlayback() async throws {
        let trial = ProjectionTrial()
        defer { trial.close() }
        trial.inaccessible = false
        var seed = trial.state
        let receipts = seed.advance(seed.schedule.take - 144, streets: .east)
        guard seed.goods.stool == 4, seed.goods.forge == 0 else { throw Failure("Missing tray") }
        try VillageLedger(directory: trial.root).commit(seed, events: receipts)
        let relay = ReplyRelay(saver: trial.channel, omit: 3, omitRepeat: true)
        func open(_ expected: VillageState) throws -> VillageRuntime {
            let owner = VillageRuntime { nil }
            try owner.activate(support: trial.root, channel: relay.app, streets: .east) {
                $0 == .east && PowerPolicy.permitsMotion
            }
            guard owner.state == expected else { throw Failure("Changed checkpoint after lost reply") }
            return owner
        }
        var owner = try open(seed)
        defer { owner.close() }
        var admissions = [VillageState]()
        let render = trial.runtime.changed
        trial.runtime.changed = { [weak trial] in
            if let trial { admissions.append(trial.runtime.state) }
            render?()
        }
        let suspend = trial.runtime.suspend
        var atExpiry: VillageState?
        trial.runtime.suspend = { [weak trial] in
            atExpiry = trial?.runtime.state
            suspend?()
        }
        let first = try await trial.connected()
        guard admissions == [seed],
              let player = trial.views[0].video.player as? AVQueuePlayer, let item = player.currentItem
        else { throw Failure("No market item or incorrect initial admission") }
        let meter = LiveAudioMeter()
        player.volume = 0
        defer { player.isMuted = true }
        try await meter.attach(to: item)
        guard player.volume == 0, player.isMuted, player.rate == 1 else { throw Failure("Unsafe test player") }
        // The renewal we intend to lose must follow a playing pair and a
        // fresh signal. Do not count audio prepared before the playhead.
        let position = player.currentTime()
        guard position.isNumeric else { throw Failure("Missing playhead") }
        let start = Int(position.seconds * 1000), hits = meter.hits
        player.isMuted = false
        var heard: Int?
        // A new tap can buffer over a second ahead of the playhead.
        // Renew during that preroll, so the deliberate loss still leaves
        // time for a normal 500 ms repeat callback before expiry.
        let secondDue = relay.confirmedAt + 0.95
        try await wait("Missing fresh audio or second confirmation") {
            if trial.acknowledgements == [first], ProcessInfo.processInfo.systemUptime >= secondDue {
                trial.runtime.renew()
            }
            if heard == nil, meter.hits >= hits + 4, meter.milliseconds >= start + 200 {
                heard = meter.milliseconds
            }
            guard let heard, trial.acknowledgements == [first, first] else { return false }
            return player.currentTime().seconds * 1000 >= Double(heard)
        }
        guard player.currentItem === item, player.volume == 0, !player.isMuted,
              player.rate == 1, PowerPolicy.permitsMotion else { throw Failure("Market changed") }
        try await wait("Missing third pulse") {
            trial.runtime.renew()
            return relay.withheld != nil
        }
        let renewal = trial.renewals()
        defer { renewal.cancel() }
        let checkpoint = owner.state
        guard let late = relay.withheld, late.ticket == first, late.number == 3,
              relay.acknowledgements == 3, trial.acknowledgements == [first, first],
              owner.reserved, checkpoint.goods.stool == 4, checkpoint.elapsed > seed.elapsed,
              trial.views[0].video.player === player, player.volume == 0, player.rate == 1,
              trial.views[1].video.player?.isMuted == true, trial.views[1].video.player?.rate == 1
        else { throw Failure("Lost the wrong reply or wrong presentation") }

        try await trial.ended(2)
        try await wait("Missing immediate abandon") { !owner.reserved && !relay.endings.isEmpty }
        let age = ProcessInfo.processInfo.systemUptime - relay.confirmedAt
        guard let atExpiry, atExpiry.village == seed.village, owner.state == checkpoint, owner.failure == nil
        else { throw Failure("Lost reply moved owner from \(checkpoint.elapsed) to \(owner.state.elapsed) or lost the snapshot") }
        guard player.isMuted, player.items().isEmpty else { throw Failure("Lost reply retained a live queue") }
        guard relay.acknowledgements == 3, relay.repeatRequests.count == 1,
              relay.repeatRequests[0].ticket == first, relay.repeatRequests[0].number == 3, relay.repeats == 1
        else {
            throw Failure("Lost reply saw \(relay.acknowledgements) confirmations, " +
                          "\(relay.repeatRequests.count) requests and \(relay.repeats) repeats by \(Int(age*1000)) ms")
        }
        guard relay.endings == [.abandon], age < SceneEnvelope.lifetime - 0.05
        else { throw Failure("Lost reply ended with \(relay.endings) after \(Int(age*1000)) ms") }
        owner.close()
        try await Task.sleep(for: .milliseconds(250))
        let count = meter.count
        trial.signals.send(.ack, late.ticket, number: late.number)
        try await Task.sleep(for: .seconds(2))
        guard trial.acknowledgements == [first, first, first], trial.session.resting, trial.detached,
              admissions == [seed], meter.count == count,
              try VillageLedger(directory: trial.root).restore() == checkpoint else {
            throw Failure("Late reply revived the presentation or changed the save")
        }

        owner = try open(checkpoint)
        let next = try await trial.connected(reversed: true)
        guard next != first, admissions == [seed, checkpoint] else { throw Failure("Restart skipped a pose") }
        try await wait("Pickup missing after restart") {
            owner.state.goods.forge == 4 && trial.runtime.state.goods.forge == 4
        }
        trial.session.settle(removing: trial.views)
        try await trial.ended(0)
        try await wait("Fresh dismissal retained the writer") { !owner.reserved && relay.endings.count == 2 }
        owner.close()
        let end = owner.state
        var expected = seed
        expected.advance(end.elapsed - seed.elapsed, streets: .east)
        guard relay.endings == [.abandon, .finish], owner.failure == nil, end == expected,
              end.goods.forge == 4, try VillageLedger(directory: trial.root).restore() == end,
              meter.count == count else { throw Failure("Wrong final pickup or old audio resumed") }
        print("Dropped both copies of reply 3, owner held", checkpoint.elapsed, "player at expiry", atExpiry.elapsed,
              "projected forge", atExpiry.goods.forge, "abandoned in", Int(age * 1000),
              "ms, no tap callbacks in two seconds, one saved pickup by", end.elapsed)
    }
}
