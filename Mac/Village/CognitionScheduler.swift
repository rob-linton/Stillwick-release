import Foundation

/// Secondary lane on the existing owner clock. Scheduled decisions get first
/// refusal. Reuse spare time for independent residents and replies.
/// A failed request cannot retry until the world changes. Only the next owner sample may apply the result.
@MainActor
final class CognitionScheduler {
    private var queue = CognitionQueue()
    private var task: Task<Void, Never>?
    private var ready: (CognitionOpportunity, LanguageEngine.Answer)?
    private var attempted: Int?
    private var prior: Int?
    private var started: Double?
    private var workload = AIWorkload()
    private var reason = "Waiting for playback"
    private var day = 0
    private var enabled = false
    private var admissionAt = -Double.infinity
    private var now: Double { ProcessInfo.processInfo.systemUptime }
    var working: Bool { task != nil }

    func overlap(endingAt end: Double) -> Double { workload.overlap(endingAt: end) }

    func spent(at instant: Double) -> Int { workload.microseconds(at: instant) }

    func display(_ engine: LanguageEngine) -> (LanguageReading, CognitionTelemetry) {
        engine.measurement(day: day, reason: reason, pending: queue.count)
    }

    func maintain(_ state: VillageState, engine: LanguageEngine, permitted: () -> Bool) {
        day = state.date.day
        guard now >= admissionAt else { return }
        admissionAt = now + 0.4
        enabled = permitted()
        if enabled {
            engine.prepare()
        } else {
            stop(reason: "Waiting for idle or power")
            engine.stop()
        }
    }

    func stop(reason: String = "Playback paused") {
        enabled = false
        self.reason = reason
        task?.cancel()
        task = nil
        if let start = started { account(start: start, end: now) }
        ready = nil
        queue = CognitionQueue()
        // Keep the attempt and charged time across pause and host handoff.
    }

    private func account(start: Double, end: Double) {
        workload.record(seconds: max(0, end - start), finished: end)
        started = nil
    }

    func sample(_ agent: inout VillageAgent, engine: LanguageEngine, reserved: Bool,
                remaining: Double, permitted: () -> Bool) -> Bool {
        guard enabled, agent.clock.living else { return false }
        let state = agent.state
        let revision = state.neighbourhood.revision
        if let (event, answer) = ready {
            if revision == attempted, let last = state.reflections.last,
               last.tick / NeighbourShift.midpoint == revision,
               state.elapsed - last.tick < CognitionRecord.spacing { return false }
            ready = nil
            reason = "Waiting for next decision"
            guard permitted(), revision == attempted, CognitionBudget.canPublish(at: state.elapsed),
                  let record = event.makeRecord(in: state, choice: answer.choice,
                                                aim: answer.aim, model: answer.model, line: answer.line, policyEvidence: answer.policyEvidence, argument: answer.argument) else { return false }
            return agent.accept(record)
        }
        guard task == nil else { return false }
        if reserved {
            queue = CognitionQueue()
            reason = "Comparing futures"
            return false
        }
        guard attempted != revision || prior != state.reflections.last?.tick,
              CognitionRecord.available(revision, in: state, preparing: true) else {
            reason = "Waiting for next decision"
            return false
        }
        queue.refresh(state)
        guard queue.count > 0 else { reason = "Waiting for an event"; return false }
        let speed = engine.reading.tenthsPerSecond
        guard let window = CognitionBudget.reflectionWindow(tick: state.elapsed, remaining: remaining,
                                                            warmRate: speed) else {
            reason = remaining < CognitionBudget.minimumWindow ? "Minute budget reached" : "Waiting for next decision"
            return false
        }
        guard engine.reading.phase == "ready", permitted(), let event = queue.take() else { return false }
        attempted = revision
        prior = state.reflections.last?.tick
        let subject = (state.lineage.person(event.actor)?.name ?? "Resident") + " · " + event.kind.title
        let start = now
        started = start
        reason = "Preparing a thought"
        task = Task { [weak self] in
            let answer = await engine.reflect(event, subject: subject, revision: revision, deadline: start + window, snapshot: state)
            guard !Task.isCancelled, let self else { return }
            let end = self.now
            self.account(start: start, end: end)
            self.task = nil
            self.queue = CognitionQueue()
            self.reason = "Waiting for next decision"
            if let answer, end <= start + window { self.ready = (event, answer) }
        }
        return false
    }
}
