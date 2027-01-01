/// Follow an enacted proposal from its last measured ballot, even if the
/// law expires early. Later votes and events are part of what we observe.
struct ForecastReview: Codable, Equatable {
    let tick: Int
    let policy: CouncilPolicy
    let condition: CouncilCondition?
    let predictions: [PolicyHorizon]
    var alternatives: [PolicyEvidence.Row]?
    var duration: Int { predictions.count == 4 ? 1440 : 672 }
    var samples, closed, jobs: Int
    var readings = [Reading]()

    struct Reading: Codable, Equatable {
        let closed, jobs: Int
        var community: CommunityOutlook? = nil
    }

    init?(_ term: CouncilTerm) {
        guard let p = term.projection, let horizons = p.proposed.horizons else { return nil }
        tick = p.tick
        policy = term.policy
        condition = term.condition
        predictions = horizons
        alternatives = p.alternatives.map { [p.current] + $0 }
        samples = p.samples
        closed = p.closed
        jobs = p.finished
        if samples == 144 { readings.append(Reading(closed: closed, jobs: jobs)) }
    }

    mutating func observe(_ boundary: Int, in state: VillageState) {
        let half = NeighbourShift.midpoint
        guard samples < duration, boundary / half == tick / half + samples + 2 else { return }
        samples += 1
        closed += state.places.sites.filter { $0.built && $0.wear == 3 }.count
        jobs += state.collective.projects.filter { $0.status == .completed && $0.updated == boundary - half }.count
        if samples == 144 || samples == 336 || samples == 672 || samples == 1440 {
            readings.append(Reading(closed: closed, jobs: jobs, community: predictions.count == 4 ? CommunityOutlook(state) : nil))
        }
    }

    private var validComparison: Bool {
        guard let first = predictions.first else { return false }
        let selected = PolicyEvidence.Row(policy: policy, closed: first.closed, finished: first.finished,
                                          strained: first.strained, condition: condition, horizons: predictions)
        guard let alternatives else { return predictions.count == 3 && selected.valid }
        return predictions.count == 4 && !alternatives.isEmpty && alternatives[0].policy == nil &&
            PolicyEvidence(rows: alternatives + [selected]).valid
    }

    var report: String? {
        guard let observed = readings.last else { return nil }
        let estimate = predictions[readings.count - 1]
        let name = policy.title + (condition.map { " + " + $0.title } ?? "")
        return "\(name), \(estimate.days)d since ballot. Expected \(estimate.closed) closed site half-hours and \(estimate.finished) jobs. Observed \(observed.closed) and \(observed.jobs), including later events."
    }

    func valid(through now: Int) -> Bool {
        guard tick > 0, tick <= now, predictions.map(\.days) == (duration == 1440 ? [3, 7, 14, 30] : [3, 7, 14]),
              validComparison, readings.allSatisfy({ $0.community?.valid != false }),
              predictions.allSatisfy({ $0.valid && $0.cases == predictions.first?.cases }),
              (0...duration).contains(samples), samples <= (now - tick) / NeighbourShift.midpoint,
              (0...8 * samples).contains(closed), (0...samples).contains(jobs),
              readings.count == predictions.filter({ $0.days * 48 <= samples }).count else { return false }
        var previous = Reading(closed: 0, jobs: 0)
        for (p, r) in zip(predictions, readings) {
            guard r.closed >= previous.closed,
                  r.closed <= min(closed, p.days * 384), r.jobs >= previous.jobs,
                  r.jobs <= min(jobs, p.days * 48) else { return false }
            previous = r
        }
        return true
    }
}

extension PoliticalMemory {
    mutating func followForecasts(_ tick: Int, in state: VillageState) {
        if let active = state.council.term, let ballot = active.projection?.tick,
           ballot > (forecasts.last?.tick ?? 0), let review = ForecastReview(active) {
            let limit = state.council.mode.usesResearch ? 16 : 8
            if forecasts.count == limit { forecasts.removeFirst() }
            forecasts.append(review)
        }
        for i in forecasts.indices where forecasts[i].samples < forecasts[i].duration {
            forecasts[i].observe(tick, in: state)
        }
    }
}
