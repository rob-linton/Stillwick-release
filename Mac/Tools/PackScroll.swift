import AppKit
import CoreText
import ImageIO
import UniformTypeIdentifiers

/// Typeset the scroll once at build time. The host only places a single
/// transparent drawing, independent of movie scale and village lighting.
@main
enum PackScroll {
    enum Failure: Error { case paper, canvas, lettering(String), output }
    static let ink = CGColor(srgbRed: 0.105, green: 0.145, blue: 0.23, alpha: 1)
    static let lacquer = CGColor(srgbRed: 0.54, green: 0.17, blue: 0.09, alpha: 1)
    static let gold = CGColor(srgbRed: 0.63, green: 0.39, blue: 0.12, alpha: 1)

    static func main() throws {
        let args = CommandLine.arguments
        guard args.count == 3,
              let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: args[1]) as CFURL, nil),
              let paper = CGImageSourceCreateImageAtIndex(source, 0, nil),
              paper.width == 2 * paper.height else { throw Failure.paper }
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let canvas = CGContext(data: nil, width: 1088, height: 544, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: space,
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { throw Failure.canvas }
        canvas.scaleBy(x: 2, y: 2)
        canvas.saveGState()
        canvas.interpolationQuality = .high
        canvas.setShadow(offset: CGSize(width: 0, height: -3), blur: 7,
                         color: CGColor(srgbRed: 0.08, green: 0.04, blue: 0.05, alpha: 0.55))
        canvas.draw(paper, in: CGRect(x: 10, y: 5, width: 524, height: 262))
        canvas.restoreGState()

        try letter(canvas)
        guard let image = canvas.makeImage(),
              let file = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[2]) as CFURL,
                                                         UTType.png.identifier as CFString, 1, nil)
        else { throw Failure.output }
        CGImageDestinationAddImage(file, image, nil)
        guard CGImageDestinationFinalize(file) else { throw Failure.output }
    }

    static func letter(_ c: CGContext) throws {
        func line(_ copy: String, _ font: String, _ size: CGFloat, at y: CGFloat, width: CGFloat,
                  colour: CGColor = ink, tracking: CGFloat = 0) throws {
            let string = NSAttributedString(string: copy, attributes: [
                .font: CTFontCreateWithName(font as CFString, size, nil),
                .foregroundColor: colour, .kern: tracking
            ])
            let text = CTLineCreateWithAttributedString(string)
            let box = CTLineGetBoundsWithOptions(text, [.useGlyphPathBounds])
            guard !box.isEmpty, box.width <= width, !copy.contains("\n") else { throw Failure.lettering(copy) }
            c.textPosition = CGPoint(x: 272 - box.midX, y: y)
            CTLineDraw(text, c)
        }

        try line(ScrollText.title, "Baskerville-SemiBoldItalic", 37, at: 187, width: 190)
        for direction in [-1.0, 1.0] {
            c.saveGState()
            c.translateBy(x: 272, y: 198)
            c.scaleBy(x: direction, y: 1)
            ornament(c)
            c.restoreGState()
        }
        try line(ScrollText.subtitle, "AvenirNext-DemiBold", 15.5, at: 165, width: 370,
                 colour: lacquer, tracking: 0.85)

        guard ScrollText.lines.count == 3 else { throw Failure.lettering("Expected three lines") }
        for (index, words) in ScrollText.lines.enumerated() {
            try line(words, "Georgia", 19, at: CGFloat(137 - index * 23), width: 414)
        }
        try line(ScrollText.imprint, "AvenirNext-DemiBold", 12.5, at: 65, width: 400,
                 colour: lacquer, tracking: 1.35)
    }

    /// Paired gilt leaves on either side of the village name.
    private static func ornament(_ c: CGContext) {
        c.setFillColor(gold)
        c.move(to: CGPoint(x: 112, y: -0.7))
        c.addLine(to: CGPoint(x: 178, y: 0))
        c.addLine(to: CGPoint(x: 112, y: 0.7))
        c.fillPath()
        for angle in [-0.55, 0, 0.55] {
            c.saveGState()
            c.translateBy(x: 104, y: 0)
            c.rotate(by: angle)
            c.move(to: CGPoint(x: 0, y: 0))
            c.addQuadCurve(to: CGPoint(x: 14, y: 0), control: CGPoint(x: 6, y: 4))
            c.addQuadCurve(to: CGPoint(x: 0, y: 0), control: CGPoint(x: 6, y: -4))
            c.fillPath()
            c.restoreGState()
        }
        c.setFillColor(lacquer)
        c.fillEllipse(in: CGRect(x: 97, y: -2, width: 4, height: 4))
    }
}
