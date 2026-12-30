import SwiftUI

struct JournalChronicle: View {
    let book: JournalBook
    @Binding var quarter: Int?
    @Binding var filter: JournalFilter
    let inspect: (Int) -> Void
    let follow: (Int) -> Void

    private var current: Int { book.state.lineage.day / 90 }
    private var page: Int { quarter ?? current }
    private var season: VillageSeason { VillageSeason(day: page*90) }
    private var year: Int { page / 4 + 1 }
    private var timeline: [JournalEntry] {
        filter == .all ? book.timeline : book.timeline.filter(filter.includes)
    }

    var body: some View {
        let rows = timeline
        let selected = quarter.map { block in rows.filter { $0.day / 90 == block } } ?? rows
        JournalSplit {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    JournalLabel("Browse entries")
                    Picker("Show entries", selection: $filter) {
                        ForEach(JournalFilter.allCases, id: \.self) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }.labelsHidden()
                    Button { quarter = nil } label: {
                        HStack {
                            Label("All years", systemImage: "books.vertical")
                            Spacer()
                            Text("\(rows.count)").monospacedDigit()
                        }.fontWeight(.semibold).padding(10)
                            .foregroundStyle(quarter == nil ? JournalInk.paper : JournalInk.indigo)
                            .background(quarter == nil ? JournalInk.indigo : .clear, in: RoundedRectangle(cornerRadius: 7))
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain)
                    JournalRule().padding(.vertical, 4)
                    HStack {
                        Button { quarter = page - 4 } label: { Image(systemName: "chevron.left") }
                            .disabled(year == 1).help("Previous year")
                        Menu("Year \(year)") {
                            ForEach(1...current/4+1, id: \.self) { value in
                                Button("Year \(value)") { quarter = min(current, (value-1)*4 + page%4) }
                            }
                        }.menuStyle(.borderlessButton).fixedSize().padding(.horizontal, 6)
                        Button { quarter = min(current, page+4) } label: { Image(systemName: "chevron.right") }
                            .disabled(year == current/4+1).help("Next year")
                    }.buttonStyle(.plain).frame(maxWidth: .infinity)
                    VStack(spacing: 4) {
                        ForEach(0..<4, id: \.self) { offset in
                            seasonLink((year-1)*4 + offset, rows: rows)
                        }
                    }
                    JournalRule().padding(.vertical, 4)
                    JournalNote("Counts follow the selected entries. The register keeps family milestones. Encounters cover the most recent visits and gatherings.")
                }.padding(22)
            }
        } page: {
            ScrollView {
                VStack(alignment: .leading, spacing: 19) {
                    JournalHarvest(record: book.state.neighbourhood.seasonalRecords.last {
                        $0.season == season && $0.year == year
                    }, season: season, year: year)
                    JournalRule()
                    JournalLabel(quarter == nil ? filter.rawValue : "\(season.title)  ·  \(filter.rawValue)")
                    JournalEvents(book: book, rows: selected, follow: follow, inspect: inspect)
                }.padding(.horizontal, 30).padding(.vertical, 22)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }.id(page.description + (quarter == nil ? "all" : "one") + filter.rawValue)
        }
    }

    private func seasonLink(_ block: Int, rows: [JournalEntry]) -> some View {
        let name = VillageSeason(day: block*90)
        let chosen = quarter == block
        let count = rows.filter { $0.day/90 == block }.count
        return Button { quarter = block } label: {
            HStack(spacing: 10) {
                Image(systemName: name.emblem).frame(width: 18)
                Text(name.title)
                if current == block {
                    Image(systemName: "circle.fill").font(.system(size: 5)).accessibilityLabel("Current season")
                }
                Spacer()
                Text(block <= current ? String(count) : "–").monospacedDigit()
            }.fontWeight(.medium).padding(10)
                .foregroundStyle(chosen ? JournalInk.paper : JournalInk.pine)
                .background(chosen ? JournalInk.pine : .clear, in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
        }.buttonStyle(.plain).opacity(block > current ? 0.45 : 1).disabled(block > current)
    }
}

private struct JournalHarvest: View {
    let record: SeasonRecord?
    let season: VillageSeason
    let year: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(season.title) market, Year \(year)").font(JournalInk.title(25))
            if let record {
                HStack(spacing: 6) {
                    count(record.harvest, "Fruit picked", "leaf.fill")
                    count(record.imports, "Cart fruit", "shippingbox.fill")
                    count(record.fish, "Fish landed", "fish.fill")
                    count(record.gifts, "Loaves given", "gift.fill")
                }
                JournalNote("Totals count goods that reached the market or a household on watched days.")
            } else {
                JournalNote("There are no saved market totals for this season.")
            }
        }
    }

    private func count(_ value: Int, _ title: String, _ image: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 8) {
                Image(systemName: image).foregroundStyle(JournalInk.pine)
                Text(String(value)).font(JournalInk.title(24))
            }
            Text(title).font(.system(size: 12, weight: .medium)).foregroundStyle(JournalInk.faint)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}
