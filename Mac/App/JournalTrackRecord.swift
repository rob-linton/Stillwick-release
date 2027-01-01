import SwiftUI

struct JournalTrackRecord: View {
    let book: JournalBook
    let bundle: Bundle
    @Binding var selection: JournalStudyBookmark
    let follow: (JournalDestination) -> Void
    let showPolicy: (CouncilPolicy) -> Void

    var body: some View {
        let council = book.state.council
        let people = (council.research?.people ?? []).sorted {
            $0.attempts == $1.attempts ? $0.resident.id < $1.resident.id : $0.attempts > $1.attempts
        }
        if let focus = people.first(where: { $0.resident.id == selection.resident }) ?? people.first {
            let resident = focus.resident
            let record = council.inquiries?.expertise.first(where: { $0.person.id == resident.id })
            JournalSplit {
                JournalStudyIndex(title: "Residents", records: people, key: \.resident.id, focus: resident.id,
                                  choose: { selection.resident = $0 }) { person in
                    let count = person.attempts
                    return (book.socialName(person.resident.id),
                            count > 0 ? "\(person.correct) of \(count) matched" : "Awaiting a review")
                }
            } page: {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        profile(focus)
                        if let record, record.total > 0 {
                            JournalExpertise(record: record)
                        } else {
                            JournalNote("No subject assessments are on record for this resident yet.")
                        }
                        JournalRule()
                        JournalLabel("Personal reviews")
                        let judgements = (council.research?.judgements ?? []).filter { $0.resident == resident }
                        if judgements.isEmpty { JournalNote("No recent personal reviews remain in the journal.") }
                        ForEach(Array(judgements.reversed().enumerated()), id: \.offset) { _, item in
                            judgement(item)
                        }
                    }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
                }.id(resident.id)
            }
        } else {
            SocietyEmpty(symbol: "person.2", title: "No individual assessments yet",
                         explanation: "Refresh after the next village review to see which expectations held up.")
        }
    }

    private func profile(_ person: ResearchProfile) -> some View {
        let id = person.resident.id
        return HStack(spacing: 14) {
            if let relative = book.people[id] {
                Button { follow(.resident(id)) } label: {
                    JournalPortrait(person: relative, day: book.state.lineage.day, bundle: bundle, width: 58)
                }.buttonStyle(.plain).accessibilityLabel("Visit \(person.resident.name)’s family record")
            }
            VStack(alignment: .leading, spacing: 5) {
                JournalLabel("Personal judgement", JournalInk.silk)
                Text(book.socialName(id)).font(JournalInk.title(26))
                Text(person.attempts == 0 ? "No reviewed predictions" :
                    "\(person.correct) of \(person.attempts) matched the result")
                    .font(.system(size: 13, weight: .medium)).fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                JournalLabel("Confidence", JournalInk.silk)
                Text("\(person.confidence) / 100").font(JournalInk.title(22))
            }
        }.padding(14).foregroundStyle(JournalInk.paper)
            .background(JournalInk.indigo, in: RoundedRectangle(cornerRadius: 10))
    }

    private func judgement(_ item: PersonalJudgement) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                JournalLabel(item.correct ? "Expectation met" : "Unexpected result",
                             item.correct ? JournalInk.pine : JournalInk.lacquer)
                Spacer()
                Text(JournalBook.watched(item.tick)).font(.caption).foregroundStyle(JournalInk.faint)
            }
            let position = item.supported ? "supported" : "opposed"
            let forecast = item.expected ? "expected it to pass its review" : "expected it to miss its target"
            Text("\(item.resident.name) \(position) the rule and \(forecast).")
                .font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            HStack {
                JournalCommunityLink(title: item.policy.title) { showPolicy(item.policy) }
                Spacer()
                JournalNote("Confidence  \(item.before) → \(item.after)")
            }
            JournalRule()
        }
    }
}

private struct JournalExpertise: View {
    let record: EarnedExpertise
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            JournalLabel("Subject assessments", JournalInk.pine)
            LazyVGrid(columns: [.init(.flexible(), spacing: 22), .init(.flexible())], spacing: 13) {
                ForEach(InquirySubject.allCases, id: \.self) { subject in
                    let n = record.samples(subject), score = record.score(subject)
                    VStack(spacing: 5) {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(subject.title).font(.system(size: 13, weight: .semibold))
                            Spacer(minLength: 0)
                            Text(n > 0 ? "\(score)  ·  \(n) " + (n == 1 ? "case" : "cases") : "—")
                                .font(.caption).monospacedDigit().foregroundStyle(JournalInk.pine)
                        }
                        GeometryReader { box in
                            Capsule().fill(JournalInk.margin).overlay(alignment: .leading) {
                                Capsule().fill(JournalInk.pine)
                                    .frame(width: n == 0 ? 0 : box.size.width * CGFloat(score) / 100)
                            }
                        }.frame(height: 5).accessibilityHidden(true)
                    }.accessibilityElement(children: .combine)
                }
            }
            JournalNote("Scores reflect how often votes aligned with later results. Each starts with two hits and two misses to temper early changes. The count shows actual votes assessed.")
            if record.corrections > 0 {
                JournalNote("\(record.corrections) revised votes aligned with the outcome.")
            }
        }
    }
}
