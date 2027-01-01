import SwiftUI

enum StudyExperiment: String, CaseIterable {
    case ballots = "Ballots", carts = "Carts", errors = "Errors"
}

/// Forecasts and replayed priorities are separate experiments. A replay
/// changes just the queue rule, with the original bidders held fixed.
struct JournalAlternatives: View {
    let council: VillageCouncil
    @Binding var selection: JournalStudyBookmark
    let showPolicy: (CouncilPolicy) -> Void

    var body: some View {
        let forecasts = Array((council.outlook?.forecasts ?? []).reversed())
        let carts = Array((council.research?.comparisons ?? []).reversed())
        let ballot = forecasts.first(where: { $0.tick == selection.ballot }) ?? forecasts.first
        let priority = carts.first(where: { $0.tick == selection.cart }) ?? carts.first
        JournalSplit {
            VStack(spacing: 0) {
                Picker("Experiment", selection: $selection.experiment) {
                    ForEach(StudyExperiment.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented).labelsHidden().padding(.horizontal, 14).padding(.top, 16)
                if selection.experiment == .ballots {
                    JournalStudyIndex(title: "Enacted rules", records: forecasts, key: \.tick,
                                      focus: ballot?.tick ?? -1, choose: { selection.ballot = $0 }) { trial in
                        (trial.policy.title, JournalBook.watched(trial.tick))
                    }
                } else if selection.experiment == .carts {
                    JournalStudyIndex(title: "Contested orders", records: carts, key: \.tick,
                                      focus: priority?.tick ?? -1, choose: { selection.cart = $0 }) { trial in
                        let winner = trial.options.first { $0.id == trial.selected }?.place.title ?? "Public work"
                        return (winner, JournalBook.watched(trial.tick))
                    }
                } else {
                    JournalNote("The village keeps the original forecasts. Recent errors help residents judge future closure estimates for the same policy and time span.").padding(18)
                    Spacer()
                }
            }
        } page: {
            if selection.experiment == .ballots, let ballot {
                JournalBallotReview(review: ballot, showPolicy: showPolicy).id(ballot.tick)
            } else if selection.experiment == .carts, let priority {
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        StudyHeading(symbol: "cart", heading: "Order  ·  " + JournalBook.watched(priority.tick),
                                     title: "Who got the cart?", detail: priority.text)
                        JournalLabel("Replay with the same bids")
                        ForEach(priority.variants, id: \.self) { line in
                            Text(line).font(JournalInk.prose(16))
                            JournalRule()
                        }
                        JournalNote("Each row shows which bid would rank first under that priority. The original order still stands.")
                    }.padding(20)
                }.id(priority.tick)
            } else if selection.experiment == .errors, let errors = council.research?.errors, !errors.isEmpty {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 13) {
                        StudyHeading(symbol: "plusminus", heading: "Forecast errors", title: "What changed?",
                                     detail: "Observed results minus the original forecasts")
                        ForEach(Array(errors.reversed().enumerated()), id: \.offset) { _, sample in
                            JournalLabel(JournalBook.watched(sample.tick))
                            Text(sample.text).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
                            JournalRule()
                        }
                    }.padding(20)
                }
            } else {
                SocietyEmpty(symbol: "chart.xyaxis.line", title: "No results yet",
                             explanation: selection.experiment == .carts ? "The next contested cart order will leave a record of the original bids." :
                                "A policy enacted with a forecast starts a comparison. The village checks the first result after three days.")
            }
        }
    }
}
