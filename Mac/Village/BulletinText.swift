extension PlaceAction {
    func report(_ names: String, _ site: PlaceRecord) -> String {
        let place = site.kind.title.lowercased()
        switch self {
        case .prepare: return "\(names) prepared the site for the \(place)."
        case .build: return "The \(place) is taking shape under \(names)’s hands."
        case .finish:
            if let dedication = site.dedication { return "\(names) planted a tree in memory of \(dedication.name)." }
            return "\(names) put the finishing touches on the \(place)."
        case .tend: return "\(names) tended the \(place)."
        case .repair: return "\(names) mended the \(place)."
        case .visit: return "\(names) stopped by the \(place)."
        case .celebrate: return "\(names) lit the festival lanterns."
        }
    }
}

extension StoryKind {
    func report(_ a: String, _ b: String) -> String {
        switch self {
        case .walk: return "\(a) took a walk with \(b)."
        case .wave: return "\(a) waved to \(b) in the street."
        case .tea: return "\(a) and \(b) caught up over tea."
        case .comfort: return "\(a) kept \(b) company after a loss."
        case .escort: return "\(a) and \(b) walked together."
        case .flowers: return "\(a) brought flowers for \(b)."
        case .share: return "\(a) shared a meal with \(b)."
        case .repay: return "\(a) returned \(b)’s kindness with a meal."
        case .picnic: return "\(a) and \(b) joined the spring picnic."
        case .lanterns: return "\(a) and \(b) gathered under the summer lanterns."
        case .feast: return "\(a) shared the harvest with \(b)."
        case .fireside: return "\(a) and \(b) found a warm spot by the fire."
        case .traveller: return "\(a) met \(b) after the airship arrived."
        case .rivalry: return "\(a) and \(b) passed without a greeting."
        }
    }
}

extension LifeEvent {
    func report(_ line: Lineage) -> String {
        let a = Villager.name(id: subject, appearance: appearance)
        let b = other.flatMap(line.person)?.name ?? "a neighbour"
        switch kind {
        case .adoption: return "\(a) has a new home with \(b)."
        case .birth: return "The village welcomed baby \(a)."
        case .courtship: return "\(a) and \(b) began courting."
        case .death, .funeral: return "Neighbours gathered to remember \(a)."
        case .inheritance: return "\(b) received an inheritance from \(a)."
        case .lesson: return "\(a) studied with \(b)."
        case .retirement: return "\(a) retired from work."
        case .succession: return "\(a) took up a new trade."
        case .wedding: return "\(a) and \(b) were married."
        case .arrival: return "\(a) settled in Stillwick."
        case .departure: return "\(a) left the village."
        }
    }
}

extension TradeFact.Kind {
    var caption: String? {
        switch self {
        case .sown: return "A fresh crop of grain went into the ground."
        case .milled: return "The mill turned grain into fresh flour."
        case .harvest: return "The grain harvest came in."
        case .breakdown: return "The market cart broke down on its round."
        case .forged: return "The forge finished a new pin for the cart."
        case .fitted: return "The carpenter fitted the new cart pin."
        case .resumed: return "The repaired cart completed its delivery."
        case .mended: return "The workshop finished a batch of mending."
        default: return nil
        }
    }
}

extension PostStep {
    func report(_ a: String) -> String? {
        switch self {
        case .wrote: return "\(a) finished a letter."
        case .posted: return "\(a) posted the mail."
        case .sorted: return "\(a) sorted the mail for the next flight."
        case .departed: return "The airship set off with the post."
        case .delivered: return "The airship brought mail for \(a)."
        case .read: return "\(a) opened the post."
        case .replied: return "\(a) prepared a reply."
        case .finished: return "A visit brought \(a)’s plan to life."
        default: return nil
        }
    }
}
