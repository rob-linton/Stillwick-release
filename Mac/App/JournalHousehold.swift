import SwiftUI

/// A home can support several residents. Read its shared balance once,
/// keeping household credits separate from the market tills.
struct JournalHousehold: View {
    let book: JournalBook
    let person: Villager
    let follow: (Int) -> Void

    var body: some View {
        if let home = book.state.homes.account(for: person.id) {
            VStack(alignment: .leading, spacing: 13) {
                HStack {
                    JournalLabel("Household \(home.home + 1)")
                    Spacer()
                    Text(home.members.count == 1 ? "Lives alone" : "\(home.members.count) at home")
                        .font(.system(size: 12, weight: .medium)).foregroundStyle(JournalInk.faint)
                }
                HStack(spacing: 10) {
                    figure(home.coins, "Credits", "wallet.bifold")
                    figure(home.portions, "Portions", "basket")
                    figure(home.income, "Income today", "arrow.down.left")
                    figure(home.expenses, "Spent today", "arrow.up.right")
                }
                let others = home.members.filter { $0 != person.id }
                if !others.isEmpty {
                    HStack(alignment: .firstTextBaseline, spacing: 13) {
                        Text("At home with").font(.system(size: 13)).foregroundStyle(JournalInk.faint)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 87), alignment: .leading)], alignment: .leading) {
                            ForEach(others, id: \.self) { id in
                                Button { follow(id) } label: {
                                    HStack(spacing: 5) {
                                        Text(book.name(id))
                                        Image(systemName: "arrow.up.right").font(.system(size: 10))
                                    }
                                }.buttonStyle(.plain).foregroundStyle(JournalInk.pine)
                            }
                        }.font(.system(size: 13, weight: .semibold))
                    }
                }
            }.padding(15).background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 10))
        }
        relatives
        let transfers = book.state.homes.transfers.reversed().filter {
            $0.from == person.id || $0.to == person.id || $0.sponsor == person.id
        }
        if !transfers.isEmpty {
            JournalRule()
            JournalLabel("Recent household exchanges")
            ForEach(transfers.indices, id: \.self) { index in
                let transfer = transfers[index]
                VStack(alignment: .leading, spacing: 5) {
                    Text(JournalBook.date(transfer.day)).font(.system(size: 12, weight: .medium))
                        .foregroundStyle(JournalInk.faint)
                    Text(exchange(transfer)).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func exchange(_ move: HouseTransfer) -> String {
        let from = book.name(move.from), to = book.name(move.to)
        if let id = move.sponsor {
            let sponsor = book.name(id)
            let fee = move.coins == 1 ? "\(sponsor) paid \(from) one coin." : "No coin changed hands."
            return "\(from) delivered a portion to \(to) for \(sponsor). \(fee)"
        }
        var parts = [String]()
        if move.coins > 0 { parts.append(move.coins == 1 ? "one credit" : "\(move.coins) credits") }
        if move.portions > 0 { parts.append(move.portions == 1 ? "one portion" : "\(move.portions) portions") }
        let amount = parts.joined(separator: " and ")
        switch move.kind {
        case .inheritance: return "\(to) inherited \(amount) from \(from)."
        case .support: return "\(from) sent \(amount) to help \(to)."
        case .gift: return "\(from) gave \(to) \(amount)."
        }
    }

    private func figure(_ value: Int, _ label: String, _ image: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Label(String(value), systemImage: image).font(JournalInk.title(22)).foregroundStyle(JournalInk.pine)
            Text(label).font(.system(size: 12, weight: .medium)).foregroundStyle(JournalInk.faint)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var relatives: some View {
        let links = book.links(person)
        if !links.isEmpty {
            JournalLabel("Family & teachers")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 152), alignment: .leading)],
                      alignment: .leading, spacing: 12) {
                ForEach(links.indices, id: \.self) { index in
                    let entry = links[index]
                    Button { follow(entry.id) } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.label).font(.system(size: 12)).foregroundStyle(JournalInk.faint)
                            HStack {
                                Text(book.name(entry.id)).font(JournalInk.title(19))
                                Image(systemName: "arrow.up.right").font(.system(size: 11))
                            }.foregroundStyle(JournalInk.pine)
                        }.contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
            }
        } else if book.state.lineage.person(person.id) == nil {
            JournalNote("This resident has no surviving household or family links in the register.")
        }
    }
}
