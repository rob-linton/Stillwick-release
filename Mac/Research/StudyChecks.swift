enum StudyChecks {
    static func run() throws {
        var network = NetworkMeasures()
        let open: Set<ResidentPair> = [ResidentPair(1, 2), ResidentPair(2, 3)]
        let closed = open.union([ResidentPair(3, 1)])
        network.sample(adults: [1, 2, 3, 4], edges: open, previous: [])
        network.sample(adults: [1, 2, 3], edges: closed, previous: open)
        network.sample(adults: [1, 2], edges: [], previous: closed)
        guard network.isolatedAdultDays == 3, network.adultDays == 9,
              network.closedTriples == 3, network.triples == 4, network.retainedPairDays == 2,
              network.survivingPairDays == 3 else { throw StudyFailure("Network fixture failed.") }

        var conditions = AdaptationTrace()
        let short = HouseAccount(home: 0, members: [1, 2], portions: 1)
        for _ in 0..<4 { conditions.sample([short]) }
        conditions.sample([HouseAccount(home: 2, members: [1], portions: 1)])
        guard conditions.counts.prolongedShortages == 2, conditions.counts.recoveredShortages == 1,
              conditions.counts.deficitPortions == 4, conditions.counts.shortDays == 8,
              conditions.counts.residentDays == 9 else { throw StudyFailure("Shortage fixture failed.") }

        var trace = SettlementTrace()
        trace.gift(from: 1, to: 2, at: 1)
        trace.gift(from: 2, to: 1, at: 2)
        trace.gift(from: 1, to: 2, at: 3)
        trace.gift(from: 2, to: 1, at: 8 * ThoughtRecord.day)
        trace.meeting(.rivalry, cast: [1, 2], at: 1)
        trace.meeting(.walk, cast: [2, 1], at: 2)
        trace.counts.finish()
        guard trace.counts.returnedGifts == 1, trace.counts.gifts == 4,
              trace.counts.distinctPairs == 1, trace.counts.laterNonRivalMeetings == 1,
              trace.counts.diversityBits == 1, EconomicMeasures.gini([0, 0]) == nil,
              EconomicMeasures.gini([8, 8]) == 0, EconomicMeasures.gini([0, 8]) == 0.5
        else { throw StudyFailure("Settlement or economy fixture failed.") }
    }
}
