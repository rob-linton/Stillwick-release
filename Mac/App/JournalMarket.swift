import SwiftUI

/// A ledger reads the same immutable snapshot as Field Notes. Selecting
/// a repair filters recorded events and never issues an order to the cart.
struct JournalMarket: View {
    let book: JournalBook
    @State private var focus: Int?

    private var repairIDs: [Int] { Set(book.repairs.compactMap(\.repair)).sorted(by: >) }

    var body: some View {
        if let trade = book.state.neighbourhood.trade {
            let ids = repairIDs
            let selected = focus.flatMap { ids.contains($0) ? $0 : nil }
            let facts = selected == nil ? Array(trade.facts.reversed()) :
                book.repairs.filter { $0.repair == selected }
            JournalSplit {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        JournalLabel("Market ledger")
                        Text(status(trade)).font(JournalInk.title(24))
                        Text(trade.repairs == 1 ? "1 repair completed" : "\(trade.repairs) repairs completed")
                            .font(JournalInk.prose(15))
                        link(nil, "Recent work", selected)
                        JournalRule()
                        JournalLabel("Follow a repair")
                        if ids.isEmpty { JournalNote("The first repair will appear here when the cart breaks down.") }
                        ForEach(ids, id: \.self) { id in
                            link(id, "Cart repair \(id)", selected)
                        }
                        JournalNote("The journal keeps 36 recent entries and up to 64 repair entries. Older records may be incomplete.")
                    }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
                }
            } page: {
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        inventory(trade)
                        JournalRule()
                        JournalLabel(selected.map { "Cart repair \($0)   ·   In order" } ?? "Latest work first")
                        if facts.isEmpty { JournalNote("Work is booked. The first entries appear when the goods change hands.") }
                        ForEach(facts.indices, id: \.self) { index in
                            let fact = facts[index]
                            if index == 0 || fact.day != facts[index-1].day {
                                Text(JournalBook.date(fact.day)).font(JournalInk.title(20))
                            }
                            HStack(alignment: .firstTextBaseline, spacing: 13) {
                                Text(fact.timestamp).monospacedDigit().font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(fact.repair != nil ? JournalInk.lacquer : JournalInk.pine)
                                Text(fact.account).font(JournalInk.prose(15))
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                                if let street = fact.street {
                                    Text(street.panel.rawValue).font(.system(size: 12)).foregroundStyle(JournalInk.faint)
                                }
                            }
                        }
                    }.padding(.horizontal, 30).padding(.vertical, 22)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }.id(selected)
            }
        } else {
            Text("The market ledger opens after the current hour’s orders have settled.")
                .font(JournalInk.prose(17)).padding(26)
        }
    }

    private func link(_ id: Int?, _ title: String, _ selected: Int?) -> some View {
        Button { focus = id } label: {
            HStack {
                Image(systemName: id == nil ? "list.bullet" : "wrench.and.screwdriver")
                Text(title)
                Spacer()
            }.fontWeight(.medium).padding(10)
                .foregroundStyle(id == selected ? JournalInk.paper : JournalInk.pine)
                .background(id == selected ? JournalInk.pine : .clear, in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(selected == id ? .isSelected : [])
    }

    private func status(_ trade: TradeBook) -> String {
        switch trade.condition {
        case .ready: return "The cart is in service"
        case .broken: return "The cart needs a pin"
        case .forged: return "The new pin is ready"
        case .fitted: return "The wheel is secure"
        }
    }

    private func inventory(_ trade: TradeBook) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("From field to oven").font(JournalInk.title(25))
            HStack(spacing: 8) {
                amount("Grain at field", trade.field, "leaf")
                amount("Grain at mill", trade.grain, "gearshape")
                amount("Sacks at mill", trade.sacks, "shippingbox")
                amount("Bakery flour", book.state.neighbourhood.flour, "storefront")
                amount("Loaves", book.state.neighbourhood.loaves, "basket")
            }
            JournalNote("Grain is measured by the basket and flour by the sack. Each basket makes two sacks.")
        }
    }

    private func amount(_ label: String, _ count: Int, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(String(count), systemImage: icon).font(JournalInk.title(21)).foregroundStyle(JournalInk.pine)
            Text(label).font(.system(size: 12, weight: .medium)).foregroundStyle(JournalInk.faint)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}
