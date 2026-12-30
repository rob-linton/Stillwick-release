import Foundation

extension HouseTests {
    static func generations() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        var days = 0, weddings = 0, estates = 0, support = 0, gifts = 0, peak = 0
        var balances = [VillageSeason: Int]()
        while state.lineage.day < 72_000 {
            let before = state.homes, size = state.lineage.people.count
            state.advance(half, streets: streets)
            let book = state.homes
            let meals = state.neighbourhood.market.homes.meals
            precondition(book.valid(lineage: state.lineage, tick: state.elapsed, marketMeals: meals))
            let served = book.eaten - before.eaten + book.marketMeals - before.marketMeals
            let meal = [7,19].contains(state.date.hour) && state.date.minute == 30
            precondition(served == (meal ? size : 0))
            if state.date.hour == 0 && state.date.minute == 0 {
                days += 1
                for event in state.lineage.events where event.kind == .wedding {
                    precondition(book.account(for: event.subject) == book.account(for: event.other!))
                    weddings += 1
                }
                let packed = try JSONEncoder().encode(book)
                peak = max(peak, packed.count)
                let copy = try JSONDecoder().decode(HouseholdEconomy.self, from: packed)
                precondition(copy == book)
            }
            for entry in book.transfers where entry.tick == state.elapsed {
                switch entry.kind {
                case .inheritance:
                    let home = before.account(for: entry.from)!
                    let position = home.members.firstIndex(of: entry.from)!
                    precondition(home.share(of: home.coins, at: position) == entry.coins)
                    precondition(home.share(of: home.portions, at: position) == entry.portions)
                    precondition(state.lineage.events.contains {
                        $0.kind == .inheritance && $0.subject == entry.from && $0.other == entry.to
                    })
                    estates += 1
                case .support:
                    let child = state.lineage.person(entry.from)!
                    precondition(child.parents.contains(entry.to) || child.carers.contains(entry.to))
                    precondition(state.lineage.person(entry.to)!.stage(on: state.lineage.day) == .elder)
                    support += 1
                case .gift:
                    precondition(before.canGive(from: entry.from, to: entry.to))
                    precondition(state.stories.history.last?.tick == entry.tick)
                    gifts += 1
                }
            }
            if state.date.hour == 7 && state.date.minute == 30 {
                balances[state.season, default: 0] += 1
            }
        }
        precondition(balances.count == 4 && weddings > 0 && estates > 0 && support > 0 && gifts > 0)
        precondition(state.homes.relief > 0 && state.valid)
        print("200 years,", days, "watched days,", weddings, "joint homes,", estates, "estates,",
              support, "family contributions,", gifts, "gifts,", peak, "peak household bytes at midnight")
    }
}
