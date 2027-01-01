import Foundation

/// One per presentation session, regardless of display count. Only the
/// app's owner supplies a writer. A projection can only sample the schedule.
struct VillageAgent {
    private(set) var state: VillageState
    private(set) var clock = VillageClock()
    private(set) var streets: District
    private var waitingReflection: CognitionRecord?
    private var proposal: LanguageDecision?
    var languageSignal: Int? {
        proposal?.revision == state.neighbourhood.revision ? proposal?.signal : nil
    }

    init(_ state: VillageState, streets: District) {
        self.state = state
        self.streets = streets
    }

    mutating func setPace(_ pace: VillagePace) { state.setPace(pace) }

    mutating func start(_ now: Double, streets: District) {
        if !streets.visible.isEmpty {
            state.redirect(streets)
            self.streets = streets
            clock.start(now)
        }
    }

    @discardableResult
    mutating func update(_ now: Double, pausing: Bool = false) -> [Receipt] {
        let ticks = pausing ? clock.pause(now) : clock.sample(now)
        let events = state.advance(ticks, streets: streets)
        if let record = waitingReflection, record.tick <= state.elapsed {
            waitingReflection = nil
            _ = state.applyReflection(record)
        }
        return events
    }

    @discardableResult
    mutating func accept(_ record: CognitionRecord) -> Bool {
        clock.living && record.tick == state.elapsed && state.applyReflection(record)
    }

    /// An acknowledgement can arrive before the next projection sample.
    /// Do not advance the clock to catch up with a network message.
    mutating func projectReflection(_ record: CognitionRecord) {
        guard clock.living, record.village == state.village, record.wireValid,
              record.tick > (state.reflections.last?.tick ?? -1) else { return }
        if record.tick <= state.elapsed {
            _ = state.applyReflection(record)
        } else if record.tick - state.elapsed <= 120 {
            waitingReflection = record
        }
    }
}
extension VillageAgent {
    mutating func accept(_ request: TeaRequest, label: Int, visit: Int? = nil) -> Bool {
        guard clock.living, TeaRequest(state) == request, let invite = request.invitation(label: label, visit: visit) else { return false }
        state.record(invite)
        return true
    }

    mutating func accept(_ request: HelpRequest, label: Int) -> Bool {
        guard clock.living, HelpRequest(state) == request,
              let choice = request.plan.choice(at: label) else { return false }
        state.record(choice)
        return true
    }

    mutating func accept(_ request: StoryRequest, label: Int) -> Bool {
        guard clock.living, StoryRequest(state) == request, let choice = request.choice(at: label) else { return false }
        state.record(choice)
        return true
    }

    mutating func accept(_ request: GoalRequest, label: Int) -> Bool {
        guard clock.living, request == GoalRequest(state), request.options.indices.contains(label) else { return false }
        state.record(GoalChoice(revision: request.revision, label: label))
        return true
    }

    mutating func accept(_ request: PlaceRequest, label: Int) -> Bool {
        guard clock.living, request == PlaceRequest(state), request.options.indices.contains(label) else { return false }
        state.record(PlaceChoice(revision: request.revision, label: label, site: request.sites[label]))
        return true
    }

    mutating func accept(_ request: OutlookRequest, mask: Int) -> Bool {
        guard clock.living, request == OutlookRequest(state), request.permits(mask) else { return false }
        state.record(request, mask: mask)
        return true
    }

    mutating func accept(_ decision: LanguageDecision, menu: VillageDecision) -> Bool {
        guard clock.living, let record = decision.record(menu, in: state),
              record.tick > (state.thoughts.last?.tick ?? 0),
              menu.apply(to: &self, label: decision.label, visit: decision.visit) else { return false }
        state.remember(record)
        proposal = decision
        return true
    }

    mutating func project(_ token: Int) {
        if let decision = LanguageDecision.read(token) {
            guard decision.revision == state.neighbourhood.revision, let menu = VillageDecision(state) else { return }
            _ = accept(decision, menu: menu)
            return
        }
        if let reply = OutlookRequest.read(token) {
            guard reply.revision == state.neighbourhood.revision, let request = OutlookRequest(state) else { return }
            _ = accept(request, mask: reply.mask)
            return
        }
        if let reply = PlaceChoice.read(token) {
            guard reply.revision == state.neighbourhood.revision, let request = PlaceRequest(state) else { return }
            _ = accept(request, label: reply.label)
            return
        }
        if let reply = GoalChoice.read(token) {
            guard reply.revision == state.neighbourhood.revision, let request = GoalRequest(state) else { return }
            _ = accept(request, label: reply.label)
            return
        }
        if let reply = StoryChoice.read(token) {
            guard reply.revision == state.neighbourhood.revision, let request = StoryRequest(state) else { return }
            _ = accept(request, label: reply.label)
            return
        }
        if let reply = HelpChoice.read(token) {
            guard reply.day == state.date.day, let request = HelpRequest(state),
                  let label = request.plan.options.firstIndex(where: { $0.recipient == reply.recipient }) else { return }
            _ = accept(request, label: label)
            return
        }
        guard let reply = Invitation.read(token), reply.day == state.date.day, let request = TeaRequest(state) else { return }
        _ = accept(request, label: reply.guest, visit: reply.visit)
    }
}
