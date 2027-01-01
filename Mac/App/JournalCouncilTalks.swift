import SwiftUI

/// Original positions belong to the offer. Once the sponsor consents,
/// the only tally that counts is the one on the amended proposal.
struct JournalCouncilTalks: View {
    let talks: CouncilTalks?
    let sponsor: PlacePerson
    var brief = false

    var body: some View {
        if let talks {
            if let offer = talks.amendment {
                terms(offer)
            }
            let questions = brief ? talks.questions.filter { $0.answered == nil } : talks.questions
            if !questions.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    JournalLabel(brief ? "Waiting for evidence" : "Questions before voting", JournalInk.pine)
                    ForEach(questions, id: \.tick) { question in
                        exchange(question)
                    }
                }
            }
        }
    }

    private func terms(_ offer: CouncilAmendment) -> some View {
        let accepted = offer.accepted == true
        let outcome = offer.pending ? "Awaiting \(sponsor.name)" : accepted ? "Accepted by \(sponsor.name)" :
            offer.accepted == false ? "Declined by \(sponsor.name)" : "Offer expired"
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                JournalLabel("Amendment by " + offer.mover.name)
                Spacer()
                Text(outcome).foregroundStyle(JournalInk.pine).font(.system(size: 13, weight: .semibold))
            }
            Text(offer.condition.title).font(JournalInk.title(20))
            Text(offer.condition.effect).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            JournalNote("Trade-off  ·  " + offer.condition.cost)
            if offer.pending {
                JournalNote("Reply due by " + JournalBook.watched(offer.deadline))
            } else if accepted {
                JournalNote("A new vote opened. The original votes no longer count.")
            }
            if !brief {
                if let decided = offer.decided {
                    JournalNote("Offered " + JournalBook.watched(offer.offered) + "  ·  Closed " + JournalBook.watched(decided))
                }
                if !offer.supporters.isEmpty || !offer.opponents.isEmpty {
                    JournalLabel("At the time of the offer", JournalInk.pine).padding(.top, 4)
                    JournalCouncilVotes(supporters: offer.supporters, opponents: offer.opponents)
                }
            }
        }.padding(13).frame(maxWidth: .infinity, alignment: .leading)
            .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 9))
    }

    private func exchange(_ question: CouncilQuestion) -> some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: question.answered == nil ? "clock" : "bubble.left.and.bubble.right")
                .font(.system(size: 15)).foregroundStyle(JournalInk.pine)
                .frame(width: 26, height: 26).background(JournalInk.margin, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(question.asker.name + "  ·  " + question.kind.title)
                    .font(.system(size: 14, weight: .semibold))
                if let reply = question.reply, let date = question.answered {
                    let witness = question.witness.map { $0.name + "  ·  " } ?? ""
                    JournalNote(witness + JournalBook.watched(date))
                    Text(reply).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
                    if question.witness != nil, let shift = question.change {
                        let points = (shift > 0 ? "+" : "") + String(shift)
                        JournalNote("Effect on \(question.asker.name)’s fallback preference  ·  \(points) points")
                            .help("Positive points favour the motion. The speaker can still choose either side.")
                    }
                } else {
                    JournalNote("Reply due by " + JournalBook.watched(question.deadline))
                }
                if let choice = question.followUp {
                    let next = question.followedAt.map { "  ·  " + JournalBook.watched($0) } ?? ""
                    JournalNote(question.asker.name + "’s next decision  ·  " + choice.label + next)
                }
            }
        }.accessibilityElement(children: .combine)
    }
}
