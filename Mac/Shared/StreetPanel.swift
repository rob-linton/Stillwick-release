import AppKit

/// The center panel carries the only soundtrack. Each wing is video only.
enum StreetPanel: String, CaseIterable {
    case west = "West", market = "Skygarden", east = "East"

    var poster: String { self == .market ? "sky" : rawValue }

    /// AppKit lists the primary screen first. A pair keeps the market there.
    /// A trio always reads west → market → east, even with the menu bar at one end.
    static func layout(_ frames: [CGRect]) -> [StreetPanel] {
        guard frames.count > 1 else { return frames.isEmpty ? [] : [.market] }
        let order = frames.indices.sorted {
            let a = frames[$0], b = frames[$1]
            if a.midX != b.midX { return a.midX < b.midX }
            if a.midY != b.midY { return a.midY > b.midY }
            return $0 < $1
        }
        if frames.count == 2 { return [.market, order.first == 0 ? .east : .west] }
        var result = Array(repeating: StreetPanel.market, count: frames.count)
        result[order.first!] = .west
        result[order.last!] = .east
        return result
    }

    @MainActor static var screens: [NSScreen] {
        var active: [NSScreen] = []
        for screen in NSScreen.screens {
            if active.count == allCases.count { break }
            if active.allSatisfy({ $0.frame.intersection(screen.frame).isEmpty }) {
                active.append(screen)
            }
        }
        return active
    }

    @MainActor static func panel(for screen: NSScreen) -> StreetPanel {
        let active = screens
        guard let index = active.firstIndex(of: screen) else { return .market }
        return layout(active.map(\.frame))[index]
    }

    /// System saver views are hosted remotely. Their local window may report
    /// the primary screen even when the view has the other display's dimensions.
    static func saverPanel(size: CGSize, frames: [CGRect], reported: Int?,
                           occupied: Set<StreetPanel>) -> StreetPanel? {
        let panels = layout(frames)
        let matches = frames.indices.filter { frames[$0].size == size }
        if matches.count == 1 { return panels[matches[0]] }
        if let reported, frames.indices.contains(reported),
           matches.isEmpty || matches.contains(reported),
           !occupied.contains(panels[reported]) { return panels[reported] }
        if let spare = matches.first(where: { !occupied.contains(panels[$0]) }) {
            return panels[spare]
        }
        // A reused host can briefly retain the previous generation of a view.
        return reported.flatMap { frames.indices.contains($0) ? panels[$0] : nil }
    }
}
