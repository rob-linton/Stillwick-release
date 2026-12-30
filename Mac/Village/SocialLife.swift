/// Part of the same transaction as the market, including the two people
/// whose workshop receipts fall between the market's half-hour meetings.
struct SocialLife: Codable, Equatable {
    private(set) var memories = Recollections()
    private(set) var invitation: Invitation?
    var help: HelpChoice?
    let firstHour: Int

    init(firstHour: Int = 0) { self.firstHour = firstHour }

    mutating func invite(_ choice: Invitation) { invitation = choice }

    mutating func vacate(_ former: Set<Person>) {
        memories.vacate(former)
        if former.contains(.baker) || help?.recipient.map({ former.contains(Person($0)) }) == true {
            help = nil
        }
        if let invitation, former.contains(.tea) || former.contains(Person(invitation.guest)) {
            self.invitation = nil
        }
    }

    mutating func dawn(_ day: Int) {
        memories.forget(on: day)
    }

    mutating func delivery(at tick: Int) {
        memories.share(.apprentice, .smith, .helped, .received, at: tick, slot: 8)
    }

    mutating func settle(_ booking: Booking, at tick: Int, slot: Int) {
        let call = booking.call, traveller = Person(call.traveller)
        if let receiver = call.host {
            let host = Person(receiver)
            let kinds: (Recollection.Kind, Recollection.Kind)
            if booking.waiting { kinds = (.disappointed, .disappointed) }
            else {
                switch call {
                case .visit(_, .tea): kinds = (.tea, .tea)
                case .visit: kinds = (.stroll, .stroll)
                case .giftLoaf: kinds = (.gave, .gift)
                default: kinds = call.task == .deliver ? (.helped, .received) : (.met, .met)
                }
            }
            memories.share(traveller, host, kinds.0, kinds.1, at: tick, slot: slot)
        } else if !booking.waiting {
            switch call {
            case .repair: memories.share(.smith, .fisher, .helped, .received, at: tick, slot: slot)
            case .watchOven: memories.share(.baker, .child, .taught, .learned, at: tick, slot: slot)
            default: break
            }
        }
    }
}
