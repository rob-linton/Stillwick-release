import CoreGraphics

extension DayStage {
    func pool(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ power: CGFloat,
              _ hours: DayHours = .street, _ rgb: Int = 0xffa330) {
        add(.bloom(rgb), x, y, w, h, hours, power)
    }

    func lamp(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ hours: DayHours = .street) {
        let size = max(w, h)
        pool(x, y, 5.8 * size, 5.6 * size, 0.45, hours, 0xff7616)
        pool(x, y, 2.5 * size, 2.3 * size, 0.63, hours)
        add(.paper, x, y, w, h, hours, 1)
    }

    func jewel(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat) {
        pool(x, y, 5 * w, 4.5 * w, 0.47, .street, 0x21eae4)
        add(.glass, x, y, w, w, .street, 0.95)
    }

    /// Top left, outer box, difference in height between left and right lintel.
    func window(_ x: CGFloat, _ y: CGFloat, _ w: Int, _ h: Int, _ dy: Int,
                _ columns: Int, _ rows: Int, _ hours: DayHours, _ strength: CGFloat = 0.86) {
        let width = CGFloat(w), height = CGFloat(h)
        let cx = x + width / 2, cy = y + height / 2
        pool(cx, cy, width * 2.7, height * 3.4, strength * 0.45, hours, 0xff8536)
        add(.window(w, h, dy, columns, rows), cx, cy, width, height, hours, strength)
    }

    func water(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ hours: DayHours = .street,
               _ rgb: Int = 0xffca72) {
        pool(x, y, 1.8 * w, 1.65 * h, 0.17, hours, rgb)
        add(.glints(rgb), x, y, w, h, hours, 0.96, .reflection)
    }

    func mist(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat) {
        add(.bloom(0xfff3de), x, y, width, 0.22 * width, .mist, 0.65, .mist)
        add(.bloom(0xfff2cd), x - 0.16 * width, y + 15, width * 0.8, width * 0.12, .mist, 0.51, .mist)
    }

    func fireflies(_ places: [(CGFloat, CGFloat)]) {
        for (index, point) in places.enumerated() {
            add(.insect, point.0, point.1, 22, 22, .insects, 1, .firefly(index))
        }
    }
}
