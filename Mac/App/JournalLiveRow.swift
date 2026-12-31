import SwiftUI

private extension BulletinKind {
    var mark: String {
        switch self {
        case .work: return "hammer"
        case .family: return "house"
        case .post: return "envelope"
        case .place: return "map"
        case .memory: return "book"
        case .social: return "person.2"
        case .season: return "leaf"
        case .trade: return "basket"
        }
    }
}

struct JournalLiveRow: View {
    let line: JournalLiveLine
    let latest: Bool

    var body: some View {
        let time = VillageDate(ticks: line.tick)
        HStack(spacing: 18) {
            VStack(alignment: .trailing, spacing: 3) {
                Text(String(format: "%02d:%02d", time.hour, time.minute))
                    .font(JournalInk.title(21)).monospacedDigit()
                Text(line.date).font(.system(size: 12))
                    .foregroundStyle(latest ? JournalInk.silk : JournalInk.faint)
            }.frame(width: 142, alignment: .trailing)
            ZStack {
                Rectangle().fill(JournalInk.edge).frame(width: 1)
                Circle().fill(latest ? JournalInk.silk : JournalInk.margin)
                    .overlay(Circle().stroke(latest ? JournalInk.gold : JournalInk.edge))
                    .frame(width: 36, height: 36)
                Image(systemName: line.category?.mark ?? "brain").font(.system(size: 16, weight: .medium))
                    .foregroundStyle(latest ? JournalInk.indigo : JournalInk.pine)
            }.accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                JournalLabel(line.heading, latest ? JournalInk.silk : JournalInk.lacquer)
                Text(line.text).font(JournalInk.prose(17)).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }.padding(.vertical, 14).frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.trailing, 18)
        .foregroundStyle(latest ? JournalInk.paper : JournalInk.indigo)
        .background(latest ? JournalInk.indigo : .clear, in: RoundedRectangle(cornerRadius: 9))
        .accessibilityElement(children: .combine)
    }
}
