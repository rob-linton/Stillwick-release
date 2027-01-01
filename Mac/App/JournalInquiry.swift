import SwiftUI

/// Read only a case's recorded witnesses and decisions. A single archive
/// entry can outlive the finer-grained hearing minutes.
struct JournalInquiry: View {
    let book: JournalBook
    @Binding var selection: JournalStudyBookmark
    let showPolicy: (CouncilPolicy) -> Void

    var body: some View {
        let ledger = book.state.council.inquiries
        let records = [ledger?.active].compactMap { $0 } + (ledger?.closed ?? []).reversed()
        if let item = records.first(where: { $0.id == selection.inquiry }) ?? records.first {
            JournalSplit {
                JournalStudyIndex(title: "Inquiries", records: records, key: \.id, focus: item.id,
                                  choose: { selection.inquiry = $0 }) {
                    ($0.subject.title, "Day \(VillageDate(ticks: $0.opened).day)  ·  " + $0.status)
                }
            } page: {
                let minutes = (ledger?.events ?? []).filter { $0.id == item.id }
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        StudyHeading(symbol: "magnifyingglass", heading: "Inquiry \(item.id)  ·  " + item.status,
                                     title: item.subject.title, detail: "Opened " + JournalBook.watched(item.opened))
                        HStack(alignment: .top, spacing: 24) {
                            person("Raised by", item.reporter)
                            if let lead = item.investigator { person("Investigated by", lead) }
                            Spacer()
                        }
                        HStack(spacing: 10) {
                            Image(systemName: "doc.text.magnifyingglass").foregroundStyle(JournalInk.pine)
                            JournalNote("\(item.sources) independent " + (item.sources == 1 ? "record" : "records") +
                                        "  ·  \(item.repeated) repeated " + (item.repeated == 1 ? "report" : "reports"))
                            Spacer()
                            let counts = item.after.map { "\(item.before) → \($0) " } ?? "\(item.before) "
                            Text(counts + item.subject.unit + (item.after == nil ? " at opening" : " per two days"))
                                .font(.caption).foregroundStyle(JournalInk.faint)
                        }
                        if let result = item.finding ?? item.result {
                            VStack(alignment: .leading, spacing: 6) {
                                JournalLabel(item.finding == nil ? "Outcome" : "Finding", JournalInk.pine)
                                Text(result).font(JournalInk.prose(16))
                                if item.finding != nil, let review = item.result {
                                    JournalRule()
                                    JournalLabel("Follow-up", JournalInk.pine)
                                    Text(review).font(JournalInk.prose(15))
                                }
                            }.fixedSize(horizontal: false, vertical: true)
                                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                                .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 9))
                        }
                        JournalCommunityLink(title: "Policy record  ·  " + item.policy.title) { showPolicy(item.policy) }
                        JournalRule()
                        JournalLabel("Proceedings  ·  Latest first")
                        if minutes.isEmpty {
                            JournalNote("The detailed minutes are no longer retained. The case summary remains on record.")
                        }
                        ForEach(Array(minutes.reversed().enumerated()), id: \.offset) { index, event in
                            InquiryMinute(event: event, last: index == minutes.count - 1)
                        }
                    }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
                }.id(item.id)
            }
        } else {
            SocietyEmpty(symbol: "magnifyingglass", title: "No inquiries on record",
                explanation: "Residents can raise concerns about village life. Refresh after a hearing to see who took part, the evidence they used and what changed.")
        }
    }

    private func person(_ heading: String, _ resident: PlacePerson) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            JournalLabel(heading)
            if book.state.lineage.person(resident.id) != nil {
                JournalCommunityLink(title: book.socialName(resident.id)) { selection.person(resident.id) }
            } else {
                Text(resident.name).font(JournalInk.title(17))
            }
        }
    }
}

private struct InquiryMinute: View {
    let event: InquiryEvent
    let last: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 4) {
                Circle().fill(JournalInk.pine).frame(width: 9, height: 9)
                if !last {
                    Rectangle().fill(JournalInk.gold.opacity(0.7)).frame(width: 1.5)
                }
            }.padding(.top, 4).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline) {
                    JournalLabel(event.kind.title, JournalInk.pine)
                    Spacer()
                    Text(JournalBook.watched(event.tick)).monospacedDigit()
                }.font(.caption).foregroundStyle(JournalInk.faint)
                Text(event.summary).font(JournalInk.prose(16))
                if let before = event.before, let after = event.after {
                    Text("Two-day comparison  ·  \(before) → \(after) " + event.subject.unit)
                        .font(.system(size: 14, weight: .semibold)).monospacedDigit()
                        .foregroundStyle(after <= before ? JournalInk.pine : JournalInk.lacquer)
                }
                JournalNote(event.source)
            }.fixedSize(horizontal: false, vertical: true)
        }.accessibilityElement(children: .combine)
    }
}
