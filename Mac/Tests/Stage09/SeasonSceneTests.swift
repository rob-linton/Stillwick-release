import AppKit

/// Real packaged textures and model layers. View changes must never create
/// their own simulation or depend on how many displays were connected.
@main @MainActor
enum SeasonSceneTests {
    static let panels = StreetPanel.allCases
    static let streets = District(panels)
    static let hour = NeighbourShift.duration

    static func main() throws {
        let bundle = Bundle(path: CommandLine.arguments[1])!
        checkLightAndSound()
        var state = VillageState(seed: 1, streets: streets)
        state.setPace(.generations)
        let stages = panels.map { SeasonStage(panel: $0, bundle: bundle) }
        var bytes = 0
        for season in VillageSeason.allCases {
            while state.season != season || state.date.hour != 12 {
                precondition(state.lineage.day < 360)
                state.advance(hour, streets: streets)
            }
            for (panel, stage) in zip(panels, stages) {
                let size = StreetJourney.size(for: panel)
                let k: CGFloat = panel == .market ? 1 : 2
                stage.update(state, moving: true)
                let layer = stage.painting
                let image = layer.contents as! CGImage
                precondition(CGFloat(image.width) * k == size.width && CGFloat(image.height) * k == size.height)
                precondition(layer.sublayers?.count == 2 && layer.sublayers!.allSatisfy { layer.bounds.contains($0.frame) })
                var held = image.bytesPerRow * image.height
                var unique = Set<ObjectIdentifier>()
                let air = stage.air.sublayers!
                precondition(air.count == (season == .winter ? 54 : season == .summer ? 5 : 18))
                for child in air + layer.sublayers! {
                    let stamp = child.contents as! CGImage
                    if unique.insert(ObjectIdentifier(stamp)).inserted { held += stamp.bytesPerRow * stamp.height }
                }
                bytes = max(bytes, held)
                precondition(held < 7 * 1024 * 1024 && unique.count == 5)
                precondition(air.allSatisfy { $0.animation(forKey: "position") != nil })
                var further = state
                further.advance(42, streets: streets)
                stage.update(further, moving: true)
                precondition(stage.air.sublayers == air && (layer.contents as! CGImage) === image)
                let first = air[0].position
                stage.update(further, moving: false)
                precondition(air.allSatisfy { $0.animationKeys()?.isEmpty ?? true })
                precondition(first != air[0].position)
                let resumed = SeasonStage(panel: panel, bundle: bundle)
                resumed.update(further, moving: false)
                for (a, b) in zip(air, resumed.air.sublayers!) {
                    precondition(a.position == b.position && a.opacity == b.opacity && a.affineTransform() == b.affineTransform())
                }
                stage.update(further, moving: true)
                precondition(air.allSatisfy { $0.animation(forKey: "position") != nil })
                if season == .summer {
                    further.advance(7 * hour, streets: streets)
                    stage.update(further, moving: true)
                    precondition(stage.air.sublayers?.isEmpty ?? true)
                }
            }
        }
        print("All twelve seasonal plates, ornaments, motion, seek and rest passed. Peak image bytes per street", bytes)
        try midnight(bundle)
    }

    private static func checkLightAndSound() {
        for season in VillageSeason.allCases {
            var last = -1
            for minute in 0..<1440 {
                let sun = season.sun(at: minute)
                precondition((0..<1440).contains(sun) && sun >= last && sun - last <= 2)
                last = sun
                let tick = ((minute + 1080) % 1440) * 30
                let pair = MarketAmbience.night(at: tick, season: season)
                precondition((0...1.2).contains(pair.crickets) && (0...1).contains(pair.cicadas))
                precondition((0...1).contains(pair.water))
                if minute < 240 || minute > 1250 { precondition(pair.water == 1) }
                if (330...980).contains(minute) { precondition(pair.water == 0) }
                if season == .winter || (300...980).contains(minute) { precondition(pair.crickets == 0 && pair.cicadas == 0) }
                else if minute == 0 { precondition(pair.crickets > 0 && pair.cicadas == 0) }
                else if minute == 1230 { precondition(pair.crickets > 0 && pair.cicadas > 0) }
            }
            precondition(season.sun(at: 300) >= 330 && season.sun(at: 720) == 720)
        }
    }

    private static func midnight(_ bundle: Bundle) throws {
        var state = VillageState(seed: 1, streets: streets)
        state.advance(16 * hour, streets: streets)
        let cast = CastArt.prepared(bundle: bundle, state: state, panels: Set(panels))!
        let stages = panels.map { VillageStage(panel: $0, images: cast) }
        for _ in 0..<14 {
            precondition((22...23).contains(state.date.hour) || state.date.hour < 5)
            precondition(SmithPage.required(state, visible: Set(panels)).isEmpty)
            for stage in stages {
                precondition(stage.update(state, moving: true) > 0)
                for layer in stage.layers {
                    let name = layer.name ?? ""
                    if name.hasPrefix("Stillwick.Family.") || name.hasPrefix("Stillwick.Neighbour.")
                        || name == "Stillwick.Smith" || name == "Stillwick.SmithVisit" {
                        precondition(layer.isHidden, "Night visitor \(name)")
                    }
                    for part in layer.sublayers ?? [] where part.name == "Stillwick.Apprentice" {
                        precondition(part.isHidden && part.animationKeys()?.isEmpty != false)
                    }
                }
            }
            state.advance(hour / 2, streets: streets)
        }
        precondition(state.date.hour == 5 && !state.neighbourhood.bookings.isEmpty)
        print("All streets quiet from 22:00 to 05:00, including the workshop")
    }
}
