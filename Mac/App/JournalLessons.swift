import SwiftUI

struct JournalLessons: View {
    let book: JournalBook
    let person: Int

    var body: some View {
        let lessons = book.state.social.learning.history.reversed().filter { $0.actor == person }
        if !lessons.isEmpty {
            VStack(alignment: .leading, spacing: 11) {
                JournalLabel("Changes through experience")
                ForEach(Array(lessons.enumerated()), id: \.offset) { _, lesson in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        VStack(alignment: .leading, spacing: 4) {
                            let other = lesson.partner.map { "  ·  " + book.socialName($0) } ?? ""
                            Text(lesson.reason.title + other).font(JournalInk.title(16))
                            JournalNote(JournalBook.watched(lesson.tick))
                        }
                        Spacer(minLength: 0)
                        Text(lesson.quality.title)
                        Text("\(lesson.before) → \(lesson.after)").monospacedDigit().bold()
                            .foregroundStyle(lesson.after < lesson.before ? JournalInk.lacquer : JournalInk.pine)
                    }.font(.system(size: 13)).accessibilityElement(children: .combine)
                }
            }.padding(14).background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 10))
        }
    }
}
