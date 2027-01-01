import SwiftUI

/// The open day stays outside the comparison bars. A family-calendar leap
/// or partial first day must not mimic a period of falling participation.
struct JournalCommunityHealth: View {
    let council: VillageCouncil
    @Binding var selection: Int?

    var body: some View {
        let days = council.history + (council.today.samples > 0 ? [council.today] : [])
        if let day = days.first(where: { $0.day == selection }) ?? days.last {
            JournalSplit {
                ScrollView {
                    VStack(alignment: .leading, spacing: 4) {
                        JournalLabel("Watched days").padding(.horizontal, 12).padding(.bottom, 5)
                        ForEach(days.reversed(), id: \.day) { entry in
                            SocietyIndexRow(title: "Day \(entry.day)" + (entry.day == council.today.day ? "  ·  Today" : ""),
                                            detail: count(entry), selected: day.day == entry.day) {
                                selection = entry.day == council.today.day ? nil : entry.day
                            }
                        }
                    }.padding(14)
                }
            } page: {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Day \(day.day)").font(JournalInk.title(27))
                            Spacer()
                            JournalNote("\(day.samples) of 48 half-hour readings")
                        }
                        let full = council.history.filter { $0.samples == 48 }
                        JournalLabel("Households and public work")
                        VStack(spacing: 9) {
                            ForEach(JournalHealthMetric.allCases, id: \.self) { field in
                                metric(field, day: day, full: full)
                                JournalRule()
                            }
                        }
                        if let start = full.first, let end = full.last {
                            JournalNote("The bars cover complete watched days \(start.day)–\(end.day), oldest first. Each row starts at zero and uses its own scale. Gold marks the selected day when complete.")
                        } else {
                            JournalNote("The history bars start after the first full watched day.")
                        }
                        JournalLabel("Orders by street")
                        HStack(spacing: 24) {
                            ForEach(Array(Visit.allCases.enumerated()), id: \.offset) { index, street in
                                JournalNote("\(street.panel.rawValue)  ·  \(day.ordersByStreet[index])")
                            }
                        }
                        JournalNote("Closed hours add up across sites. Two sites closed for half an hour count as one site-hour. Trust is the mean of recorded relationships, with 50 until the first tie. A dash means the shopping check has yet to run.")
                    }.padding(20)
                }.id(day.day)
            }
        } else {
            SocietyEmpty(symbol: "chart.bar", title: "Community health",
                         explanation: "The first half-hour reading will start a history of public work and household conditions.")
        }
    }

    private func count(_ day: CouncilDay) -> String {
        let count = day.speakers == 1 ? "1 speaker" : "\(day.speakers) speakers"
        return count + "  ·  " + (day.orders == 1 ? "1 order" : "\(day.orders) orders")
    }

    private func metric(_ field: JournalHealthMetric, day: CouncilDay, full: [CouncilDay]) -> some View {
        let scale = max(full.map(field.value).max() ?? 0, 1)
        return HStack(spacing: 12) {
            Text(field.rawValue).font(.system(size: 14, weight: .medium))
                .frame(width: 174, alignment: .leading)
            Text(field.reading(day)).font(.system(size: 15, weight: .semibold))
                .monospacedDigit().foregroundStyle(JournalInk.pine)
                .frame(width: 90, alignment: .trailing)
            Spacer(minLength: 0)
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(full, id: \.day) { sample in
                    Button { selection = sample.day } label: {
                        VStack(spacing: 0) {
                            Spacer(minLength: 0)
                            RoundedRectangle(cornerRadius: 2)
                                .fill(sample.day == day.day ? JournalInk.gold :
                                      field.value(sample) == 0 ? JournalInk.edge : JournalInk.pine)
                                .frame(height: max(2, 22 * CGFloat(field.value(sample)) / CGFloat(scale)))
                        }.frame(width: 12, height: 22).contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityLabel("Day \(sample.day), \(field.rawValue), \(field.reading(sample))")
                        .help("Day \(sample.day)  ·  " + field.reading(sample))
                }
            }
        }.frame(minHeight: 22).accessibilityElement(children: .contain)
    }
}

private enum JournalHealthMetric: String, CaseIterable {
    case closed = "Closed site-hours", short = "Homes short of food", gap = "Household wealth gap"
    case trust = "Social trust", speakers = "Council speakers", payers = "Contributing homes"
    case done = "Completed projects", repairs = "Of those, repairs", failed = "Unfunded closures"
    case changes = "Changed votes", repeats = "Repeat contributions", refunds = "Reimbursements"

    func value(_ day: CouncilDay) -> Int {
        switch self {
        case .closed: return day.closedHalfHours
        case .short: return day.shortages
        case .gap: return day.wealthGap
        case .trust: return day.trust
        case .speakers: return day.speakers
        case .payers: return day.contributors
        case .done: return day.completions
        case .repairs: return day.repairs
        case .failed: return day.failures
        case .changes: return day.approvals
        case .repeats: return day.repeatPayers
        case .refunds: return day.refunds
        }
    }

    func reading(_ day: CouncilDay) -> String {
        switch self {
        case .closed: return String(format: "%.1f h", Double(value(day)) / 2)
        case .gap: return day.wealthGap == 1 ? "1 coin" : "\(day.wealthGap) coins"
        case .trust: return "\(day.trust) / 100"
        case .short: return !day.shopped ? "—" : "\(day.shortages) of \(day.households)"
        default: return String(value(day))
        }
    }
}
