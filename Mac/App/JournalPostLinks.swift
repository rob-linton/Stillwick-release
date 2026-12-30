import SwiftUI

/// Residents, goals and letters have independent ID spaces. Open only
/// the requested record, even after Refresh has dropped an older thread.
enum JournalDestination {
    case story(Int), ambition(Int), letter(Int), resident(Int), involving(Int)
}

struct JournalBookmark {
    var goal: Int?
    var letter: Int?
    var resident: Int?

    mutating func follow(_ destination: JournalDestination) -> JournalTab {
        resident = nil
        switch destination {
        case .story(let id): goal = id; return .stories
        case .ambition(let id): goal = id; return .ambitions
        case .letter(let id): letter = id; return .post
        case .resident: return .families
        case .involving(let id):
            goal = nil
            resident = id
            return .stories
        }
    }
}

struct JournalJump: View {
    let label: String
    let target: JournalDestination
    let follow: (JournalDestination) -> Void

    init(_ label: String, _ target: JournalDestination, _ follow: @escaping (JournalDestination) -> Void) {
        self.label = label
        self.target = target
        self.follow = follow
    }

    var body: some View {
        Button { follow(target) } label: {
            HStack(spacing: 4) {
                Text(label).font(.system(size: 13, weight: .semibold))
                Image(systemName: "arrow.up.right").font(.system(size: 11, weight: .semibold))
            }.foregroundStyle(JournalInk.pine).padding(.vertical, 3).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}

struct JournalPersonLink: View {
    let book: JournalBook
    let person: Int
    let follow: (JournalDestination) -> Void

    var body: some View {
        if book.people[person] != nil {
            JournalJump(book.name(person), .resident(person), follow)
                .help("Open \(book.name(person)) in Families")
        } else {
            Text(book.name(person)).foregroundStyle(JournalInk.faint)
        }
    }
}
