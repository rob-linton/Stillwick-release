import SwiftUI

/// Compare an enacted rule with its own dated target. The next term may
/// use a different target even if the neighbours choose the same rule.
struct JournalPolicies: View {
    let council: VillageCouncil
    @Binding var bookmark: JournalCommunityBookmark

    private var policies: [CouncilPolicy] {
        let preferred = [council.policy, council.motion?.policy] + council.reviews.reversed().map { $0.term.policy }
        return (preferred.compactMap { $0 } + CouncilPolicy.allCases).reduce(into: []) { result, item in
            if !result.contains(item) { result.append(item) }
        }
    }

    private func status(_ rule: CouncilPolicy) -> String {
        if council.policy == rule { return "In force" }
        if council.motion?.policy == rule { return "Under discussion" }
        if let last = council.reviews.last(where: { $0.term.policy == rule }) {
            return "Reviewed on day \(VillageDate(ticks: last.tick).day)"
        }
        if let last = council.outlook?.archive.last(where: { $0.policy == rule }) {
            return "Archived on day \(VillageDate(ticks: last.tick).day)"
        }
        if council.events.contains(where: { $0.policy == rule }) { return "In the minutes" }
        return "Available"
    }

    var body: some View {
        let list = policies
        let current = bookmark.policy ?? list.first ?? .maintenance
        JournalSplit {
            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: 4) {
                        JournalLabel("Policy register").padding(.horizontal, 12).padding(.bottom, 5)
                        ForEach(list, id: \.self) { policy in
                            SocietyIndexRow(title: policy.title, detail: status(policy), selected: current == policy) {
                                bookmark.follow(policy)
                            }.id(policy)
                        }
                    }.padding(14)
                }.onAppear { reader.scrollTo(current) }
            }
        } page: {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    VStack(alignment: .leading, spacing: 6) {
                        JournalLabel(status(current), JournalInk.silk)
                        Text(current.title).font(JournalInk.title(26))
                        Text(current.effect).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
                    }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(JournalInk.paper).background(JournalInk.indigo, in: RoundedRectangle(cornerRadius: 10))
                    let history = council.outlook?.archive.reversed().filter { $0.policy == current } ?? []
                    let tracking = council.outlook?.forecasts.reversed().filter { $0.policy == current } ?? []
                    if !history.isEmpty || !tracking.isEmpty {
                        DisclosureGroup(isExpanded: $bookmark.archive) {
                            JournalPolicyArchive(lessons: history, forecasts: tracking).padding(.top, 9)
                        } label: {
                            let reviews = history.count == 1 ? "1 review" : "\(history.count) reviews"
                            let forecasts = tracking.count == 1 ? "1 forecast" : "\(tracking.count) forecasts"
                            Text("Village memory  ·  " + reviews + (tracking.isEmpty ? "" : "  ·  " + forecasts))
                                .foregroundStyle(JournalInk.pine)
                                .font(.system(size: 14, weight: .semibold))
                        }
                    }
                    if let term = council.term, term.policy == current {
                        evidence(term, review: nil)
                    }
                    if let motion = council.motion, motion.policy == current {
                        if motion.kind == .repeal { JournalLabel(motion.title) }
                        JournalCouncilTalks(talks: motion.talks, sponsor: motion.sponsor)
                        if let offer = motion.amendment, offer.pending, let pending = offer.projection {
                            JournalLabel("Offered terms  ·  Awaiting consent")
                            JournalPolicyForecast(projection: pending)
                        }
                        if motion.condition != nil {
                            JournalLabel("On the amended motion", JournalInk.pine)
                        }
                        JournalCouncilVotes(supporters: motion.supporters, opponents: motion.opponents,
                                            abstainers: motion.abstainers)
                        if let projection = motion.projection {
                            JournalProjectionComparison(projection: projection)
                        }
                    }
                    let past = council.reviews.reversed().filter { $0.term.policy == current }
                    ForEach(past, id: \.term.started) { review in
                        evidence(review.term, review: review)
                    }
                    if let event = council.events.last(where: { $0.policy == current }) {
                        JournalCommunityLink(title: "Read the latest debate") { bookmark.trace(event.tick, motion: event.id) }
                    }
                    if history.isEmpty && tracking.isEmpty && past.isEmpty && council.term?.policy != current {
                        JournalNote("There is no recent review of this rule. When a policy is adopted, the journal records its target before measuring the outcome.")
                    }
                }.padding(20)
            }.id(current)
        }
    }

    private func evidence(_ term: CouncilTerm, review: CouncilReview?) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                JournalLabel("Proposed by " + term.sponsor.name, JournalInk.pine)
                Spacer()
                JournalNote("Began " + JournalBook.watched(term.started))
            }
            point("scope", heading: "Public target", text: term.forecast, colour: JournalInk.indigo)
            if let review {
                let early = VillageDate(ticks: review.tick).day < term.reviewDay
                point(review.success ? "checkmark.seal" : "exclamationmark.circle",
                      heading: (early ? "Ended early" : review.success ? "Target met" : "Target missed") +
                        "  ·  Day \(VillageDate(ticks: review.tick).day)",
                      text: review.outcome, colour: review.success ? JournalInk.pine : JournalInk.lacquer)
            } else {
                point("clock", heading: "Measuring the result",
                      text: "Review due on watched day \(term.reviewDay).", colour: JournalInk.pine)
            }
            JournalCouncilVotes(supporters: term.supporters, opponents: term.opponents, abstainers: term.abstainers)
            JournalCouncilTalks(talks: term.talks, sponsor: term.sponsor)
            if let projection = term.projection {
                JournalProjectionComparison(projection: projection)
            }
            if let event = council.events.last(where: { $0.id == term.id && $0.choice != nil }) {
                JournalCommunityLink(title: "Trace the vote") { bookmark.trace(event.tick, motion: event.id) }
            }
            JournalRule()
        }
    }

    private func point(_ mark: String, heading: String, text: String, colour: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: mark).font(.system(size: 17)).foregroundStyle(colour)
                .frame(width: 24).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(heading).font(.system(size: 14, weight: .semibold)).foregroundStyle(colour)
                Text(text).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            }
        }.accessibilityElement(children: .combine)
    }
}
