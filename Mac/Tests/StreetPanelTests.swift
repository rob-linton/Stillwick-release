import Foundation

@main
struct StreetPanelTests {
    static func main() {
        let mac = CGRect(x: 0, y: 0, width: 1728, height: 1117)
        let right = CGRect(x: 1728, y: 0, width: 3440, height: 1440)
        let left = right.offsetBy(dx: -5168, dy: -100)
        let farRight = right.offsetBy(dx: 3440, dy: 200)
        precondition(StreetPanel.layout([]).isEmpty)
        precondition(StreetPanel.layout([mac]) == [.market])
        precondition(StreetPanel.layout([mac, right]) == [.market, .east])
        precondition(StreetPanel.layout([mac, left]) == [.market, .west])
        precondition(StreetPanel.layout([mac, right, left]) == [.market, .east, .west])
        precondition(StreetPanel.layout([mac, farRight, right]) == [.west, .east, .market])
        precondition(StreetPanel.layout([right, mac, left]) == [.east, .market, .west])
        let above = mac.offsetBy(dx: 0, dy: mac.height)
        precondition(StreetPanel.layout([mac, above]) == [.market, .west])
        precondition(StreetPanel.saverPanel(size: right.size, frames: [mac, right],
                                          reported: 0, occupied: []) == .east)
        precondition(StreetPanel.saverPanel(size: mac.size, frames: [mac, right],
                                          reported: nil, occupied: []) == .market)
        // Both remote windows can report the MacBook even with the ultrawide on its left.
        precondition(StreetPanel.saverPanel(size: left.size, frames: [mac, left],
                                          reported: 0, occupied: []) == .west)
        precondition(StreetPanel.saverPanel(size: mac.size, frames: [mac, left],
                                          reported: 0, occupied: [.west]) == .market)
        precondition(StreetPanel.saverPanel(size: right.size, frames: [mac, right, left],
                                          reported: 1, occupied: [.east]) == .west)
        precondition(StreetPanel.saverPanel(size: .zero, frames: [],
                                          reported: nil, occupied: []) == nil)
        print("Street layout, reversed displays, remote views and three-screen checks passed")
    }
}
