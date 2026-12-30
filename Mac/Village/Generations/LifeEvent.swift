enum LifeKind: String, Codable, CaseIterable {
    case birth, adoption, wedding, death, funeral, lesson, retirement, succession, inheritance, courtship
    case arrival, departure
}

/// Facts for the archive and for finite performances. A ceremony survives
/// a change in cast because its participants are identified by birth ID.
struct LifeEvent: Codable, Equatable {
    let id, day: Int
    let kind: LifeKind
    let subject: Int
    let other: Int?
    let witnesses: [Int]
    let trade: LifeTrade?
    let appearance: Int
    let cause: Int?
    let amount: Int

    private enum CodingKeys: String, CodingKey {
        case id = "i", day = "d", kind = "k", subject = "s", other = "o"
        case witnesses = "w", trade = "t", appearance = "a", cause = "c", amount = "n"
    }
}

extension Lineage {
    @discardableResult
    mutating func record(_ kind: LifeKind, _ subject: Villager, _ other: Int? = nil,
                         witnesses: [Int] = [], trade: LifeTrade? = nil, cause: Int? = nil,
                         amount: Int = 0) -> Int {
        lastEvent += 1
        events.append(LifeEvent(id: lastEvent, day: day, kind: kind, subject: subject.id,
                                other: other, witnesses: witnesses, trade: trade ?? subject.trade,
                                appearance: subject.appearance, cause: cause, amount: amount))
        return lastEvent
    }
}
