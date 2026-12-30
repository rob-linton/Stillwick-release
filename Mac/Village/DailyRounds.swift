/// The hour supplies a few standing appointments. Empty shelves and full
/// pantries change who makes a call. Day and night share one decision clock.
enum DailyRounds {
    static func calls(_ date: VillageDate, seed: UInt64, market: Market, friends: Friendships,
                      society: SocialLife? = nil, season: VillageSeason? = .spring) -> [MarketCall] {
        let day = date.day
        var draw = VillageRandom(seed: seed &+ UInt64(day) &* 31 &+ UInt64(date.hour))
        func shopping(_ order: MarketCall) -> MarketCall {
            market.homes.needs(order.traveller) ? order : .home(order.traveller)
        }
        // Reconstruct only a pre-season snapshot's existing late call.
        if season == nil {
            if date.hour == 22 || date.hour == 23 { return draw.choose(4) == 0 ? [.home(.post)] : [] }
            if date.hour == 4 { return draw.choose(3) == 0 ? [.work(.fisher)] : [] }
        }
        let season = season ?? .spring
        switch date.hour {
        case 5:
            if season == .winter { return [.work(.baker)] }
            return [season == .summer ? .cast : .work(.fisher), .work(.baker)]
        case 6:
            let opening: [MarketCall] = [market.flour <= 3 ? .flour : .work(.merchant), .work(.post)]
            return season == .winter ? opening : opening + [.harvest]
        case 7:
            let opening: [MarketCall] = [.bake, .letter(.fruit)]
            return season == .summer || season == .winter ? opening : opening + [.cast]
        case 8: return [shopping(.fruit(.elder)), .work(.tea), .work(.child)]
        case 9:
            let bread = shopping(.bread(.merchant))
            return season == .winter ? [bread] : [.landing, bread]
        case 10:
            if season == .winter { return [shopping(.fruit(.elder)), shopping(.bread(.tea))] }
            let fishLunch = day > 1 && market.tackle > 0 && draw.choose(2) == 0
            return [shopping(.fish(.elder)), fishLunch ? .work(.tea) : shopping(.bread(.tea))]
        case 11: return [market.fruit <= season.reorderAt ? .fruitCart : .work(.merchant), shopping(.bread(.post))]
        case 12: return [.cast, .visit(.child, .elder), .work(.tea)]
        case 13: return [shopping(.bread(.fruit)), .work(.post)]
        case 14:
            let lesson = society != nil && market.possible(.bake, day: day) && Person.child.character.curiosity > draw.choose(12)
            return [.landing, .bake, lesson ? .watchOven : .home(.child)]
        case 15:
            let addresses: [Neighbour] = [.baker, .elder, .tea]
            let address = day == 1 ? Neighbour.baker : addresses[draw.choose(addresses.count)]
            let afternoon: [MarketCall] = [market.iron == 0 ? .iron : .work(.merchant), .letter(address)]
            return season == .autumn && market.fruit < 8 ? afternoon + [.harvest] : afternoon
        case 16: return [.repair, shopping(.fish(.tea))]
        case 17: return [shopping(.fruit(.baker)), .work(.elder)]
        case 18:
            // If the morning catch was thin, send the child for a pear on
            // the way home. The elder and child share their shopping.
            let bread = shopping(.bread(.fisher))
            let learned = society?.memories.known(to: .child).contains { $0.kind == .learned && $0.day == day } == true
            // After an oven lesson the child wants a pear to share with bread.
            let target = learned ? 4 : 3
            if market.homes.portions(.cottage) < target { return [bread, .fruit(.child)] }
            return [bread, .home(.merchant), .home(.post)]
        case 19:
            let offer = society?.invitation
            let guest = offer.flatMap { $0.day == day ? $0.guest : nil }
                ?? friends.chooseGuest(for: .tea, among: Invitation.guests, day: day, draw: &draw)
            return [.visit(guest, .tea), .home(.child)]
        case 20:
            let home: [MarketCall] = [.home(.fruit), .home(.tea)]
            guard let society, friends.friendly(.baker, .child), market.possible(.giftLoaf, day: day),
                  season.offersBread(on: day, known: society.memories.known(to: .baker), draw: &draw) else { return home }
            return [.giftLoaf] + home
        case 21: return [.home(.baker)]
        default: return []
        }
    }
}
