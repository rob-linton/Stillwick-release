import SwiftUI

/// Passing nil releases the listener. The owner hands over its current
/// tail when the reader arrives, even if the other pages are hours old.
struct JournalReaderUpdate {
    let entries: ([Bulletin], Int) -> Void
    let performance: (AIPerformance?) -> Void
    let reflections: ([JournalLiveLine]) -> Void
}
typealias JournalConnection = @MainActor (JournalReaderUpdate?) -> Void

struct JournalLivePage: View {
    let connect: JournalConnection
    @Binding var day: Int?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var history: JournalLiveHistory
    @State private var performance: AIPerformance?

    init(book: JournalBook, connect: @escaping JournalConnection, day: Binding<Int?>) {
        self.connect = connect
        _day = day
        _history = State(initialValue: JournalLiveHistory(book.state.bulletins, reflections: JournalLiveLine.reflections(book.state)))
    }

    private var motion: Animation? { reduceMotion ? nil : .easeInOut(duration: 0.5) }

    var body: some View {
        let lines = history.lines
        ScrollViewReader { reader in
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Text("Around the village").font(JournalInk.title(27))
                    JournalPerformance(reading: $performance)
                        .padding(.leading, 12)
                    Spacer()
                    if history.waiting { JournalLabel("New entries") }
                    Button {
                        if history.following {
                            history.hold()
                        } else {
                            withAnimation(motion) {
                                history.follow()
                                reader.scrollTo("latest", anchor: .bottom)
                            }
                        }
                    } label: {
                        Label(history.following ? "Hold page" : "Follow latest",
                              systemImage: history.following ? "pause" : "arrow.down")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(JournalInk.pine).contentShape(Rectangle())
                    }.buttonStyle(.plain).disabled(lines.isEmpty)
                }.padding(.horizontal, 32).padding(.vertical, 16)
                JournalRule()
                JournalLanguage(reading: $performance)
                if lines.isEmpty {
                    firstPage
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(lines) { line in
                                JournalLiveRow(line: line, latest: line.id == lines.last?.id)
                                    .transition(reduceMotion ? .identity : .move(edge: .bottom).combined(with: .opacity))
                            }
                            Color.clear.frame(height: 14).id("latest")
                        }.padding(.horizontal, 26).padding(.top, 10)
                    }
                    .defaultScrollAnchor(.bottom, for: .initialOffset)
                    .onScrollPhaseChange { _, phase in
                        if phase == .interacting { history.hold() }
                    }
                    .onChange(of: lines.last?.id) {
                        if history.following {
                            withAnimation(motion) { reader.scrollTo("latest", anchor: .bottom) }
                        }
                    }
                }
            }
        }
        .onAppear {
            connect(JournalReaderUpdate(entries: { lines, today in
                day = today
                withAnimation(motion) { history.receive(lines) }
            }, performance: { performance = $0 }, reflections: { lines in
                withAnimation(motion) { history.receive(reflections: lines) }
            }))
        }
        .onDisappear { connect(nil) }
    }

    private var firstPage: some View {
        VStack(spacing: 12) {
            Image(systemName: "book").font(.title).foregroundStyle(JournalInk.lacquer)
            Text("A fresh page").font(JournalInk.title(26))
            JournalNote("Visits, deliveries and milestones will appear here as the village runs.")
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
