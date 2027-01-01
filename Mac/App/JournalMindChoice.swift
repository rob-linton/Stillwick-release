import SwiftUI

/// A local plan and a personal reflection both record an action or
/// preference, a longer-term aim and a time on the watched clock.
struct JournalMindChoice: View {
    let heading, model: String
    let tick: Int
    let text: String
    let aim: MindAim

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                JournalLabel(heading + "  ·  " + model)
                Spacer(minLength: 0)
                JournalNote(Self.stamp(tick))
            }
            Text(text).font(JournalInk.title(24)).fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                Image(systemName: "arrow.turn.down.right").accessibilityHidden(true)
                Text("Follow-up").font(.system(size: 13, weight: .semibold))
                Text(aim.title).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            }.foregroundStyle(JournalInk.pine)
        }
    }

    static func stamp(_ tick: Int) -> String {
        let date = VillageDate(ticks: tick)
        return String(format: "Day %d  ·  %02d:%02d", date.day, date.hour, date.minute)
    }
}
