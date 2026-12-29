import AppKit
import AVFoundation

/// Observe presentation positions, not just the bookings in the schedule.
/// The three-street test samples at 4 Hz and the paired soak at 1 Hz.
@MainActor
struct LiveStreetTrace {
    private struct Walk {
        var last = [StreetPanel: CGFloat]()
        var steps = [StreetPanel: Int]()

        mutating func sample(_ positions: [StreetPanel: CGFloat]) {
            for (panel, x) in positions {
                if let previous = last[panel], abs(x - previous) > 1 { steps[panel, default: 0] += 1 }
            }
            last = positions
        }
    }
    private var apprentice = Walk(), smith = Walk()
    private var waitingForSmith = false
    private var simultaneous = 0
    private var peak = 0.0
    private var samples = 0

    mutating func observe(_ views: [SkygardenView], state: VillageState) throws {
        let usage = LiveResources()
        peak = max(peak, usage.rss)
        guard peak < 2300, PowerPolicy.permitsMotion else { throw Failure("Power or memory limit") }
        var walking = [StreetPanel: CGFloat](), visiting = [StreetPanel: CGFloat]()
        var sawWalker = false, sawSmith = false, heldSmith = false
        for view in views {
            guard let player = view.video.player, player.isMuted, !player.preventsDisplaySleepDuringVideoPlayback,
                  let asset = player.currentItem?.asset as? AVURLAsset,
                  asset.url.lastPathComponent == view.panel.rawValue + ".mp4" else {
                throw Failure("Wrong sound, sleep policy or film on \(view.panel)")
            }
            for stage in view.layer?.sublayers ?? [] where !stage.isHidden {
                switch stage.name {
                case "Stillwick.MarketWalk", "Stillwick.StreetWalk":
                    guard let body = stage.sublayers?.first(where: { $0.name == "Stillwick.Apprentice" }),
                          !body.isHidden, body.animation(forKey: "walk") != nil else { continue }
                    guard !sawWalker, view.panel == .market || state.job.visit.panel == view.panel,
                          stage.mask != nil, body.contents != nil else {
                        throw Failure("Duplicate, missing or misplaced apprentice at \(state.elapsed)")
                    }
                    sawWalker = true
                    if let x = body.presentation()?.position.x { walking[view.panel] = x }
                case "Stillwick.SmithVisit":
                    guard !sawSmith, view.panel == state.job.smith.panel,
                          state.schedule.smithAway.contains(state.phase), stage.mask != nil,
                          let body = stage.sublayers?.first else {
                        throw Failure("Duplicate or misplaced smith at \(state.elapsed)")
                    }
                    sawSmith = true
                    // A visit may start with a single held pose while its sheet loads.
                    // Never count that pose as motion or accept a prolonged hold.
                    if body.animation(forKey: "visit") == nil {
                        guard !waitingForSmith else { throw Failure("Smith remained still at \(state.elapsed)") }
                        heldSmith = true
                        continue
                    }
                    if let x = body.presentation()?.position.x { visiting[view.panel] = x }
                default: break
                }
            }
        }
        waitingForSmith = heldSmith
        if walking[.east] != nil && visiting[.west] != nil { simultaneous += 1 }
        apprentice.sample(walking)
        smith.sample(visiting)
        samples += 1
    }

    func verifyPair() throws {
        let market = apprentice.steps[.market, default: 0]
        let quay = apprentice.steps[.east, default: 0]
        let visits = smith.steps[.east, default: 0]
        print("Apprentice movements on market", market, "East", quay, "smith movements on East", visits)
        guard min(market, quay, visits) >= 8 else { throw Failure("Missing movement on the paired streets") }
    }

    func verify() throws {
        print("Samples", samples, "both wings occupied", simultaneous, "peak RSS MiB", peak)
        print("Apprentice motion", apprentice.steps, "smith visits", smith.steps)
        guard simultaneous >= 8,
              StreetPanel.allCases.allSatisfy({ apprentice.steps[$0, default: 0] >= 8 }),
              [StreetPanel.east, .west].allSatisfy({ smith.steps[$0, default: 0] >= 8 })
        else { throw Failure("Insufficient movement on the booked streets") }
    }
}
