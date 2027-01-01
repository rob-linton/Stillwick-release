extension JournalChecks {
    /// Layout fixture only. The eight paths use one grid per path.
    static func comparisons(_ source: VillageState) -> VillageCouncil {
        let town = source
        var council = source.council
        let rules: [CouncilPolicy?] = [nil, .festival, .rotation, .thrift, .winter, .maintenance, .emergency, .teaching]
        var paths = rules.map { PolicyPath(rule: $0) }
        for i in paths.indices {
            paths[i].days = (1...30).map { day in
                PolicyPath.Day(closed: 8 - i, finished: day % 3 == 0 ? 1 : 0, homes: 8, struggling: day % 4,
                               community: CommunityOutlook(town, shortages: day % 4))
            }
        }
        let cases = [4194304, 0, 131072, 0, 0, 262144, 0, 0, 524288, 0, 0, 1048576, 0]
        let forecast = PolicyEvidence(paths: paths, totals: Array(repeating: cases, count: rules.count))!
        precondition(forecast.comparisons == 33_554_432)
        let path = JournalForecastPath(row: forecast.rows[1], days: 30)
        precondition(path.strain == "25.0%" && path.hours == "105.0" && path.homes == 2)
        let person = PlacePerson(id: 0, look: 0)
        var term = CouncilTerm(policy: .festival, sponsor: person, started: 1024, reviewDay: 4,
                               supporters: [person], opponents: [], target: 2, id: 1, hasModel: true)
        term.projection = CouncilProjection(tick: 1000, evidence: forecast, policy: .festival)
        var review = ForecastReview(term)!
        precondition(review.alternatives?.count == 7)
        for point in review.predictions {
            review.samples = point.days * 48
            review.closed = point.closed + 1
            review.jobs = point.finished + 2
            review.readings.append(.init(closed: review.closed, jobs: review.jobs,
                                         community: CommunityOutlook(town)))
            let tick = (review.tick / NeighbourShift.midpoint + review.samples + 1) * NeighbourShift.midpoint
            council.research?.measure([review], tick: tick)
        }
        precondition(review.valid(through: town.elapsed) && review.findings.count == 4)
        precondition(council.research?.errors.last?.days == 30)
        council.outlook?.forecasts = [review]
        let bids: [AlternativeTrial.Bid] = [
            .init(id: 2, place: .library, street: .market, repair: false, wear: 0, score: 5, actual: 5),
            .init(id: 3, place: .pier, street: .east, repair: true, wear: 3, score: 3, actual: 3)
        ]
        let replay = AlternativeTrial(tick: town.elapsed, selected: 2, options: bids, recent: .market, prolonged: false)
        precondition(replay.valid(at: town.elapsed) && replay.changed && replay.first(.emergency)?.id == 3)
        council.research?.keep(replay)
        return council
    }
}
