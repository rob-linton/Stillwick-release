import AppKit

/// One seed, two streets, the same committed morning in every shot. The
/// last few shots are later appointments on the same family calendar.
@main @MainActor
enum TradeReview {
    static let streets = District([.market, .east])

    static func main() async throws {
        let args = CommandLine.arguments
        let bundle = Bundle(path: args[1])!
        let directory = args.count > 2 ? URL(fileURLWithPath: args[2]) : nil
        func shot(_ name: String, _ state: VillageState, _ panel: StreetPanel, _ mark: Pavement,
                  _ from: Int, _ to: Int) async throws {
            var first = state
            let tick = directory == nil ? from : (from+to)/2
            first.advance(tick, streets: streets)
            precondition(first.valid && from >= 0 && to <= 1800)
            let count = (to-from)/2
            let info = "\(name), \(first.date.hour)h on \(panel.rawValue), \(count) frames\n"
            try FileHandle.standardError.write(contentsOf: Data(info.utf8))
            try await ReviewClip.draw(first, streets: streets, name: name, panel: panel, stop: mark,
                                      center: mark.x, count: count, bundle: bundle, directory: directory)
        }

        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        try await shot("Open", state, .market, Pavement(172, 720, 196), 0, 180)
        var trades = Set<ProductionShift.Kind>()
        for _ in 0..<(24*100) {
            let town = state.neighbourhood
            if state.date.day == 1, let run = town.cartRun {
                let panel = run.street.panel
                let target = CartRoad(run, district: streets, panel: panel)!.stop
                switch run.action {
                case .haul where run.load == .flour:
                    try await shot("Flour", state, panel, target, 568, 1000)
                case .breakdown:
                    try await shot("Broken pin", state, panel, target, 690, 1090)
                case .forge:
                    var smith = state
                    for _ in 0..<16 where Workshop.action(smith).clip != "work" {
                        smith.advance(90, streets: streets)
                    }
                    let start = min(1530, smith.elapsed-state.elapsed)
                    precondition(Workshop.action(smith).clip == "work")
                    try await shot("Forging", state, .market, Pavement(1402,829,186), start, start+270)
                case .fit:
                    let caller = NeighbourPlan(state).bookings.first { $0.person == .baker }!
                    try await shot("Sharing bread", state, caller.site.lane.panel, caller.target, 796, 1006)
                    try await shot("Fitting", state, panel, target, 500, 1180)
                case .resume:
                    try await shot("Back to work", state, panel, target, 972, 1312)
                default: break
                }
            }
            if let job = town.production, trades.insert(job.kind).inserted {
                let panel = job.street.panel
                let busy = NeighbourPlan(state).bookings.filter { $0.site.lane.panel == panel }
                let route = ProductionRoute(job, avoiding: Set(busy.map(\.site)),
                                            family: state.familyScene.contains { $0.panel == panel })
                try await shot(String(describing: job.kind), state, panel, route.lane.stop, 616, 980)
            }
            if trades.count == 7 && state.date.day > 1 { break }
            if state.date.day == 1 && state.date.hour == 11 {
                state.advance(NeighbourShift.midpoint, streets: streets)
                ProvisionVisual.acceptLunch(&state, streets)
                state.advance(NeighbourShift.midpoint, streets: streets)
            } else {
                state.advance(NeighbourShift.duration, streets: streets)
            }
        }
        precondition(trades.count == 7)
    }
}
