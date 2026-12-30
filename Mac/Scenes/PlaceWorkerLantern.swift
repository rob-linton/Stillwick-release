import CoreGraphics

extension StoryInk {
    /// The brass loop meets the palm at (0, 40.32) in the parcel's 48-square.
    /// Keep the light in the silk, without a live shadow or a blur pass.
    static func lantern() -> CGImage? {
        drawing(CGSize(width: 48, height: 48), density: 3) { p in
            p.oval(0, 20, 20, 18, 0xa2472a)
            p.oval(0, 20, 18, 16, 0xfb7538)
            for side: CGFloat in [-1, 1] {
                p.line(0, 40.32, 8*side, 34, 3.4, p.ink)
                p.line(0, 40.32, 8*side, 34, 1.45, p.gold)
                p.oval(9*side, 20, 6.5, 14, 0xffbe47)
                p.oval(8*side, 20, 4.9, 14, 0xffe070)
                p.line(4*side, 5, 5*side, 1, 1.64, 0xcb3f28)
            }
            p.oval(0, 20, 8.7, 14, p.cream)
            for y: CGFloat in [5,34] {
                p.line(-8, y, 8, y, 5, p.ink)
                p.line(-7, y+0.7, 7, y+0.7, 2.2, p.gold)
            }
            p.flower(0, 20, 6, 0xce323c)
        }
    }
}
