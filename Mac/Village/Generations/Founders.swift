extension Lineage {
    /// Residents 0...9 keep the personalities of the first ten neighbours.
    /// The long-standing neighbours include a grandparent and two pupils.
    mutating func populate() {
        let ages = [21, 46, 53, 28, 30, 39, 68, 9, 48, 33, 24, 41, 35, 26, 59, 32, 4, 57]
        let dispositions = [
            (6,7,9), (3,8,4), (7,9,3), (9,7,7), (8,6,9),
            (3,7,5), (6,8,4), (8,5,10), (7,4,6), (8,9,7)
        ]
        for (id, age) in ages.enumerated() {
            let role = LifeTrade.allCases.indices.contains(id) ? LifeTrade.allCases[id] : nil
            let home = id == 0 ? 2 : id == 7 ? 6 : id == 16 ? 11 : id
            let parent = id == 0 ? [2] : id == 16 ? [11] : []
            let older = id == 7 ? [6] : []
            let traits = id < dispositions.count ? dispositions[id] : (3+draw(8), 3+draw(8), 3+draw(8))
            var person = Villager(id: id, birth: -age*360, appearance: id, sociability: traits.0,
                generosity: traits.1, curiosity: traits.2, lifespan: 80+draw(11),
                parents: parent, grandparents: older, greatGrandparents: [], home: home, trade: role)
            if age < 18 { person.guardian = home; person.carers = [home] }
            if id == 7 { person.studying = .baker }
            admit(person)
        }
    }

    /// A travelling artisan takes a real place in the town. Later retirement,
    /// gifts, family relationships and mortality all apply to this person too.
    mutating func newcomer(_ trade: LifeTrade?, age: Int) {
        let worker = Villager(id: nextID, birth: day-age*360, appearance: draw(256),
            sociability: 2+draw(9), generosity: 2+draw(9), curiosity: 2+draw(9),
            lifespan: 76+draw(16), parents: [], grandparents: [], greatGrandparents: [],
            home: nextID, trade: trade)
        admit(worker)
        record(.arrival, worker)
    }
}
