import QuartzCore

/// Artist coordinates match DayLights.window, including the raked lintel.
/// Assign rooms to enduring households so different families inhabit the
/// three streets. No background texture or additional movie is needed.
struct DomesticRoom {
    let x, y, width, height, rise: CGFloat
    let home: Int
    let columns: Int
    let washing: Bool

    init(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ rise: CGFloat,
         _ columns: Int, _ home: Int, washing: Bool = false) {
        self.x = x; self.y = y; self.width = w; self.height = h - abs(rise); self.rise = rise
        self.columns = columns; self.home = home; self.washing = washing
    }

    static func placements(_ panel: StreetPanel) -> [Self] {
        switch panel {
        case .market:
            return [Self(559,310,62,33,8,6,2, washing: true), Self(1452,310,39,36,-9,4,6)]
        case .west:
            return [Self(413,106,35,34,-7,3,5), Self(402,365,30,41,-8,3,11, washing: true)]
        case .east:
            return [Self(1239,376,62,46,4,6,3, washing: true), Self(1024,266,51,27,-8,5,9)]
        }
    }

    private static let original = StreetPanel.allCases.flatMap(placements).map(\.home)

    /// Allocate vacated rooms in the same order on every display. A living
    /// household always retains first claim to its original window.
    private func family(in accounts: [HouseAccount]) -> HouseAccount? {
        if let owner = accounts.first(where: { $0.home == home }) { return owner }
        let vacancies = Self.original.filter { id in !accounts.contains { $0.home == id } }
        guard let index = vacancies.firstIndex(of: home) else { return nil }
        return accounts.lazy.filter { !Self.original.contains($0.home) }.dropFirst(index).first
    }

    /// Rooms follow households through succession. A person on duty must
    /// not be glimpsed a second time in a window.
    func indoors(_ state: VillageState) -> [Villager] {
        guard let family = family(in: state.homes.accounts) else { return [] }
        return family.members.compactMap { id in
            guard let person = state.lineage.person(id),
                  ![LifeTrade.smith, .apprentice].contains(person.trade),
                  state.life.appointment?.cast.contains(id) != true,
                  state.neighbourhood.production?.worker != id,
                  person.trade != .carpenter || state.neighbourhood.cartRun?.action != .fit,
                  state.life.available(person, in: state.neighbourhood) else { return nil }
            return person
        }
    }
}
