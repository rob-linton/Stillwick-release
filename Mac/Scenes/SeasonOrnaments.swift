import QuartzCore

/// Two small, static paintings per season. The hook and the shelf use the
/// same top-left coordinates as DayStage. Both stay below the street actors.
@MainActor
enum SeasonOrnaments {
    static func place(on parent: CALayer, panel: StreetPanel, season: VillageSeason) {
        let unit: CGFloat = panel == .market ? 1 : 2
        func mount(_ hanging: Bool, at x: CGFloat, _ y: CGFloat, _ scale: CGFloat) {
            let box =
                hanging
                ? CGRect(x: -44, y: -4, width: 88, height: 122)
                : CGRect(x: -56, y: -98, width: 112, height: 110)
            guard let ink = SeasonOrnamentInk(box: box, panel: panel) else { return }
            if hanging { ink.charm(season) } else { ink.display(season) }
            let stamp = CALayer()
            stamp.name = hanging ? "Stillwick.Season.Charm" : "Stillwick.Season.StillLife"
            stamp.contents = ink.pen.makeImage()
            stamp.frame = CGRect(
                x: unit * (x + box.minX * scale),
                y: parent.bounds.height - unit * (y + box.maxY * scale),
                width: unit * box.width * scale, height: unit * box.height * scale)
            parent.addSublayer(stamp)
        }

        switch panel {
        case .market:
            mount(true, at: 309, 497, 0.95)  // Lantern post outside the bakery.
            mount(false, at: 1272, 765, 0.82)  // Forge shelf.
        case .west:
            mount(true, at: 831, 412, 0.6)  // Red lantern post at the tram steps.
            mount(false, at: 173, 582, 0.75)  // Clockmaker's stool.
        case .east:
            mount(true, at: 1395, 453, 0.74)  // Left rib of the tea garden parasol.
            mount(false, at: 146, 663, 1)  // Front barrel along the smithy.
        }
    }
}
