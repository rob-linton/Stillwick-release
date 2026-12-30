import SwiftUI

/// A small postage stamp cut from the existing journal panorama. No new
/// artwork is fetched or decoded to open a dispatch.
struct JournalEnvelope: View {
    let book: JournalBook
    let letter: Letter
    let panorama: CGImage?

    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 9) {
                JournalLabel(letter.cargo ? "Stillwick cargo" : "Stillwick air mail", JournalInk.pine)
                Text("To \(book.name(letter.recipient))").font(.custom("Baskerville-SemiBoldItalic", size: 28))
                Text("From \(book.name(letter.sender))  ·  \(letter.origin.panel.rawValue)")
                    .font(JournalInk.prose(16))
                Text((letter.cargo ? "Packed  ·  " : "Written  ·  ") + JournalBook.stamp(letter.day, letter.start))
                    .font(.system(size: 12, weight: .medium)).foregroundStyle(JournalInk.faint)
            }
            Spacer(minLength: 0)
            stamp
        }.padding(.horizontal, 23).padding(.vertical, 21)
            .background(LinearGradient(colors: [.white, JournalInk.margin],
                                       startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(alignment: .top) { stripe }
            .overlay(alignment: .bottom) { stripe }
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(JournalInk.edge))
    }

    private var stripe: some View {
        Canvas { context, size in
            for i in 0...Int(size.width / 19) {
                let x = CGFloat(i) * 19
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x+6, y: size.height))
                context.stroke(path, with: .color(i.isMultiple(of: 2) ? JournalInk.lacquer : JournalInk.indigo),
                               lineWidth: 9)
            }
        }.frame(height: 6).clipped().accessibilityHidden(true)
    }

    private var stamp: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 3) {
                JournalLabel("Stillwick", JournalInk.pine)
                if let panorama {
                    Image(decorative: panorama, scale: 1).resizable().scaledToFill()
                        .frame(width: 94, height: 54).clipped()
                } else {
                    Image(systemName: "paperplane").frame(width: 94, height: 54)
                }
            }.padding(6).background(.white)
                .overlay(Rectangle().strokeBorder(JournalInk.pine.opacity(0.6),
                    style: StrokeStyle(lineWidth: 2, dash: [2, 3])))
                .rotationEffect(.degrees(4))
            Image(systemName: letter.cargo ? "shippingbox" : "paperplane")
                .font(.system(size: 22)).foregroundStyle(JournalInk.lacquer)
                .frame(width: 44, height: 44)
                .background(JournalInk.paper.opacity(0.91), in: Circle())
                .overlay(Circle().strokeBorder(JournalInk.lacquer, lineWidth: 2))
                .overlay(Circle().inset(by: 4).stroke(JournalInk.lacquer, lineWidth: 0.8))
                .offset(x: -75, y: 10)
        }.padding(.leading, 12).accessibilityHidden(true)
    }
}
