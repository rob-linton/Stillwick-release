import SwiftUI

/// A choice can compare the original and amended forms of the same
/// rule. Use the recorded order rather than identifying a path by policy.
struct JournalPolicyForecast: View {
    let rows: [PolicyEvidence.Row]
    @State private var days = 3

    init(evidence: PolicyEvidence, days: Int = 3) {
        rows = evidence.rows
        _days = State(initialValue: days)
    }

    init(projection: CouncilProjection) {
        rows = [projection.current, projection.proposed]
    }

    var body: some View {
        let periods = rows.first?.horizons?.map(\.days) ?? []
        let period = periods.contains(days) ? days : 3
        let paths = rows.map { JournalForecastPath(row: $0, days: period) }
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                JournalLabel(periods.isEmpty ? "Three-day forecast" : "Policy forecast", JournalInk.pine)
                Spacer()
                if !periods.isEmpty {
                    Picker("Forecast horizon", selection: $days) {
                        ForEach(periods, id: \.self) { Text("\($0) days").tag($0) }
                    }.pickerStyle(.segmented).labelsHidden().frame(width: periods.count > 3 ? 280 : 220)
                }
            }
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                GridRow {
                    Text("Rule").frame(maxWidth: .infinity, alignment: .leading)
                    Text("Closed h")
                    Text("Jobs")
                    if !periods.isEmpty { Text("Homes") }
                    Text("Strain")
                }.font(.system(size: 12, weight: .medium)).foregroundStyle(JournalInk.faint)
                ForEach(Array(paths.enumerated()), id: \.offset) { index, path in
                    GridRow {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(path.title + (index == 0 ? "  ·  Current" : ""))
                            if let terms = path.condition {
                                Text("+ " + terms).foregroundStyle(JournalInk.pine)
                            }
                        }.fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(path.hours).gridColumnAlignment(.trailing)
                        Text("\(path.jobs)").gridColumnAlignment(.trailing)
                        if !periods.isEmpty {
                            Text(path.homes.map(String.init) ?? "—").gridColumnAlignment(.trailing)
                        }
                        Text(path.strain).gridColumnAlignment(.trailing)
                    }.font(.system(size: 13, weight: index == 0 ? .semibold : .regular)).monospacedDigit()
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel((index == 0 ? "Current rule. " : "") + path.description)
                }
            }
            let count = paths.reduce(0) { $0 + $1.cases }
            JournalNote("\(count.formatted()) GPU stress cases across \(paths.count) paths. Strain is the share under household pressure. It cannot predict the chance of a missed meal.")
            JournalNote("Closed hours add up across sites." + (periods.isEmpty ? "" :
                " Homes shows how many households still needed supplies after the latest simulated morning shop."))
        }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
            .background(JournalInk.paper, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(JournalInk.edge))
    }
}

/// The legacy three-day receipt had no household count. Never turn a
/// missing count into a reassuring zero or add cases across horizons.
struct JournalForecastPath {
    let title: String
    let condition: String?
    let hours, strain: String
    let jobs, cases: Int
    let homes: Int?

    init(row: PolicyEvidence.Row, days: Int) {
        let window = row.horizons?.first { $0.days == days }
        title = row.policy?.title ?? "Ordinary queue"
        condition = row.condition?.title
        hours = String(format: "%.1f", Double(window?.closed ?? row.closed) / 2)
        jobs = window?.finished ?? row.finished
        homes = window?.struggling
        cases = row.cases
        strain = String(format: "%.1f%%", Double(window?.strained ?? row.strained) * 100 / Double(cases))
    }

    var description: String {
        let rule = title + (condition.map { ", " + $0 } ?? "")
        let need = homes.map { ", \($0) households short" } ?? ""
        return "\(rule). \(hours) closed site-hours, \(jobs) jobs finished\(need), \(strain) strain in \(cases) stress cases."
    }
}
