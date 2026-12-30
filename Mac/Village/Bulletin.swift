/// One compact, recorded fact per settlement. No wall clock or drawing
/// callback can add an entry to the journal.
enum BulletinKind: String, Codable, CaseIterable {
    case work, family, post, place, memory, social, season, trade

    var title: String {
        switch self {
        case .work: return "Work"
        case .family: return "Family"
        case .post: return "Post"
        case .place: return "Places"
        case .memory: return "Memory"
        case .social: return "Neighbours"
        case .season: return "Seasons"
        case .trade: return "Trade"
        }
    }
}

struct Bulletin: Codable, Equatable {
    let tick, day: Int
    let street: Visit?
    let kind: BulletinKind
    let text: String
    private enum CodingKeys: String, CodingKey {
        case tick = "t", day = "d", street = "s", kind = "k", text = "x"
    }
}

extension Bulletin {
    static let limit = 12

    static func report(_ tick: Int, life: VillageLife, town: Neighbourhood, post: PostOffice,
                       places: VillagePlaces, stories: VillageStories) -> Self? {
        let line = life.lineage, date = VillageDate(ticks: tick)
        func item(_ kind: BulletinKind, _ street: Visit?, _ text: String) -> Self {
            Self(tick: tick, day: line.day, street: street, kind: kind, text: text)
        }
        if date.minute == 0 {
            if date.hour == 0 {
                if let site = places.sites.first(where: { $0.transfers > 0 && $0.last == date.day }),
                   let keeper = site.custodian, let previous = site.predecessor {
                    return item(.memory, site.street, "\(keeper.name) took over the care of the \(site.kind.title.lowercased()) from \(previous.name).")
                }
                if line.day.isMultiple(of: 90) {
                    return item(.season, nil, "\(VillageSeason(day: line.day).title) has arrived in Stillwick.")
                }
            }
            if let site = places.sites.last, site.start == tick {
                let names = site.contributors.map(\.name).joined(separator: " and ")
                let text = names.isEmpty ? "\(site.founder.name) proposed a \(site.kind.title.lowercased())." :
                    "\(names) each gave a credit for the \(site.kind.title.lowercased())."
                return item(.place, site.street, text)
            }
        }
        if let event = stories.history.last, event.tick == tick, event.cast.count >= 2,
           let a = line.person(event.cast[0]), let b = line.person(event.cast[1]) {
            return item(.social, event.street, event.kind.report(a.name, b.name))
        }
        if date.minute == 30, let call = life.appointment {
            let names = call.cast.compactMap { line.person($0)?.name }
            if let work = places.call {
                let site = places.sites[work.site]
                let name = names.joined(separator: " and ")
                if work.action == .visit, let visit = places.lastVisit, visit.day == date.day,
                   visit.site == site.id, visit.remembered, date.hour == 6 {
                    return item(.memory, site.street, "\(name) returned to the \(site.kind.title.lowercased()) at dawn.")
                }
                return item(.place, site.street, work.action.report(name, site))
            }
            if let id = call.milestone, let event = line.events.first(where: { $0.id == id }) {
                return item(.family, call.street, event.report(line))
            }
        }
        if let entry = post.log.last, entry.tick == tick, let person = line.person(entry.person),
           let text = entry.step.report(person.name) { return item(.post, entry.street, text) }
        if date.minute == 30, let fact = town.trade?.facts.last(where: { $0.tick == tick && $0.kind.caption != nil }),
           let caption = fact.kind.caption { return item(.trade, fact.street, caption) }
        if date.minute == 30, post.call == nil, let call = life.appointment, let first = call.cast.first,
           let a = line.person(first) {
            if call.occasion == .work, let job = a.trade { return item(.work, call.street, "\(a.name) is at work as the village \(job.rawValue).") }
            if call.occasion == .lesson, let b = line.person(call.cast[1]) {
                return item(.family, call.street, "\(a.name) spent the hour learning from \(b.name).")
            }
        }
        return nil
    }
}

extension Bulletin {
    static func valid(_ entries: [Self], through tick: Int, day: Int) -> Bool {
        guard entries.count <= limit else { return false }
        var last = 0, date = 0
        for entry in entries {
            guard entry.tick > last, entry.tick <= tick, entry.tick.isMultiple(of: NeighbourShift.midpoint),
                  (date...day).contains(entry.day), (1...96).contains(entry.text.utf8.count),
                  entry.text.unicodeScalars.allSatisfy({ $0.properties.generalCategory != .control }) else { return false }
            last = entry.tick
            date = entry.day
        }
        return true
    }
}
