import SwiftUI

enum JournalInk {
    static let indigo = Color(red: 0.08, green: 0.16, blue: 0.26)
    static let pine = Color(red: 0.103, green: 0.33, blue: 0.32)
    static let faint = Color(red: 0.31, green: 0.36, blue: 0.39)
    static let lacquer = Color(red: 0.63, green: 0.22, blue: 0.12)
    static let gold = Color(red: 0.81, green: 0.60, blue: 0.29)
    static let silk = Color(red: 1, green: 0.89, blue: 0.66)
    static let edge = Color(red: 0.84, green: 0.78, blue: 0.65)
    static let paper = Color(red: 1.0, green: 0.983, blue: 0.94)
    static let margin = Color(red: 0.964, green: 0.936, blue: 0.863)

    static func title(_ size: CGFloat) -> Font { .custom("Baskerville-SemiBold", size: size) }
    static func prose(_ size: CGFloat) -> Font { .custom("Georgia", size: size) }
}

extension VillageSeason {
    var emblem: String {
        switch self {
        case .spring: return "camera.macro"
        case .summer: return "sun.max"
        case .autumn: return "leaf"
        case .winter: return "snowflake"
        }
    }
}

extension LifeKind {
    var seal: String {
        switch self {
        case .birth, .adoption: return "figure.and.child.holdinghands"
        case .wedding, .courtship: return "heart"
        case .lesson: return "book"
        case .retirement: return "sun.horizon"
        case .succession: return "key"
        case .death, .funeral: return "leaf"
        case .departure, .arrival: return "suitcase"
        case .inheritance: return "gift"
        }
    }
}

struct JournalLabel: View {
    let title: String
    var ink = JournalInk.lacquer
    init(_ title: String, _ colour: Color = JournalInk.lacquer) {
        self.title = title
        ink = colour
    }
    var body: some View {
        Text(title.uppercased()).font(.system(size: 11, weight: .bold)).tracking(1.65)
            .foregroundStyle(ink).fixedSize(horizontal: false, vertical: true)
    }
}

struct JournalRule: View {
    var body: some View {
        Rectangle().fill(JournalInk.edge.opacity(0.7)).frame(height: 1)
    }
}

/// Each page has its own scroll position. Keep all filters reachable on a
/// small laptop, including the index of names in a centuries-old village.
struct JournalSplit<Index: View, Page: View>: View {
    @ViewBuilder let index: Index
    @ViewBuilder let page: Page
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            index.frame(width: 242).frame(maxHeight: .infinity, alignment: .top)
                .background(JournalInk.margin)
            Rectangle().fill(JournalInk.edge).frame(width: 1)
            page.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

struct JournalNote: View {
    let words: String
    init(_ words: String) { self.words = words }
    var body: some View {
        Text(words).font(.system(size: 13)).foregroundStyle(JournalInk.faint)
            .lineSpacing(3).fixedSize(horizontal: false, vertical: true)
    }
}
