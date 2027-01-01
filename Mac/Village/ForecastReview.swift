/// Follow an enacted proposal from its last measured ballot, even if the
/// law expires early. Later votes and events are part of what we observe.
struct ForecastReview: Codable, Equatable {
    let tick: Int
    let policy: CouncilPolicy
    let condition: CouncilCondition?
    let predictions: [PolicyHorizon]
    var samples, closed, jobs: Int
    var readings = [Reading]()

    struct Reading: Codable, Equatable {
        let closed, jobs: Int
    }

    init?(_ term: CouncilTerm) {
        guard let p = term.projection, let horizons = p.proposed.horizons else { return nil }
        tick = p.tick
        policy = term.policy
        condition = term.condition
        predictions = horizons
        samples = p.samples
        closed = p.closed
        jobs = p.finished
        if samples == 144 { readings.append(Reading(closed: closed, jobs: jobs)) }
    }

    mutating func observe(_ boundary: Int, in state: VillageState) {
        let half = NeighbourShift.midpoint
        guard samples < 672, boundary / half == tick / half + samples + 2 else { return }
        samples += 1
        closed += state.places.sites.filter { $0.built && $0.wear == 3 }.count
        jobs += state.collective.projects.filter { $0.status == .completed && $0.updated == boundary - half }.count
        if samples == 144 || samples == 336 || samples == 672 {
            readings.append(Reading(closed: closed, jobs: jobs))
        }
    }

    var report: String? {
        guard let observed = readings.last else { return nil }
        let estimate = predictions[readings.count - 1]
        let name = policy.title + (condition.map { " + " + $0.title } ?? "")
        return "\(name), \(estimate.days)d since ballot. Expected \(estimate.closed) closed site half-hours and \(estimate.finished) jobs. Observed \(observed.closed) and \(observed.jobs), including later events."
    }

    func valid(through now: Int) -> Bool {
        guard tick > 0, tick <= now, predictions.map(\.days) == [3, 7, 14],
              predictions.allSatisfy({ $0.valid && $0.cases == predictions.first?.cases }),
              (0...672).contains(samples), samples <= (now - tick) / NeighbourShift.midpoint,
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
            if forecasts.count == 8 { forecasts.removeFirst() }
            forecasts.append(review)
        }
        for i in forecasts.indices where forecasts[i].samples < 672 {
            forecasts[i].observe(tick, in: state)
        }
    }
}
