import CoreGraphics

/// All offsets fit one admitted village hour. The two open palms meet
/// at tick 900. Onlookers answer in turn, a little before or after.
struct FamilyCue: Equatable {
    let start, end: Int
    let clip: String
    let returning: Bool
    var nod = false
    var exposures = 24
    var sharePlan = false

    func frame(_ track: FamilyTrack, at tick: Int) -> NeighbourCue.Frame {
        let offset = min(end-start, max(0, tick-start))
        if clip == "walk" || clip == "linked" {
            return .walk(from: track.entry, to: track.stop, steps: track.steps, reversed: returning,
                         offset: offset, length: end-start)
        }
        if nod {
            let exposure = min(11, offset * 12 / (end-start))
            return .init(foot: track.stop, index: min(exposure, 11-exposure))
        }
        if sharePlan {
            // Keep the wrists together while both read. Use the handoff
            // drawings at their original speed on each side of the hold.
            let reach = min(12, offset * 12 / 36)
            let release = max(0, 12 - (end - tick) * 12 / 36)
            return .init(foot: track.stop, index: min(23, reach + release))
        }
        let count: Int
        switch clip {
        case "unlink": count = 9
        case "turn": count = 12
        case "mourn", "teach", "sit", "rise", "listen": count = 36
        case "sip": count = 48
        case "stand": count = 1
        default: count = exposures
        }
        return .init(foot: track.stop, index: min(count-1, count * offset / (end-start)))
    }
}

extension FamilyMarch {
    func cue(_ track: FamilyTrack, at tick: Int) -> FamilyCue {
        if let meeting = scene.assembly { return assemblyCue(track, meeting: meeting, at: tick) }
        if scene.gathering != nil { return gatheringCue(track, at: tick) }
        if let place = scene.place { return placeCue(place, track, at: tick) }
        if let post = scene.post { return postCue(post, track, at: tick) }
        if let kind = scene.story { return storyCue(kind, track, at: tick) }
        let index = track.index, lead = index.isMultiple(of: 2), principal = index < 2
        let entry = 630 - travel, exit = 1170 + travel
        var lower = scene.start, result: FamilyCue?
        func until(_ offset: Int, _ action: String, _ back: Bool) {
            let upper = scene.start + offset
            if tick >= lower && tick < upper {
                result = FamilyCue(start: lower, end: upper, clip: track.page.clip(action), returning: back)
            }
            lower = upper
        }
        func play(_ action: String, _ from: Int) {
            until(from, "stand", lead)
            until(from + (action == "mourn" || action == "teach" ? 90 : 60), action, lead)
        }
        until(entry, "outside", false)
        until(630, "walk", false)
        until(660, lead ? "turn" : "stand", false)
        switch scene.occasion {
        case .wedding:
            play(principal ? "bow" : "wave", 685 + index*18)
            if principal { play("give", 870) }
            play(principal ? "wave" : "bow", 1020 - index*14)
        case .funeral:
            play("bow", 680 + index*15)
            play("mourn", 838 + index*10)
            play("bow", 1032 - index*9)
        case .work:
            play("teach", 678)
            play("give", 870)
            play("teach", 1010)
        case .lesson:
            play(index == 0 ? "bow" : "teach", 690 + index*14)
            if principal { play("give", 870) }
            play(index == 0 ? "teach" : "bow", 990 + index*16)
        case .inheritance, .retirement, .succession, .help:
            play("bow", 706 + index*16)
            if principal { play("give", 870) }
            play(scene.occasion == .inheritance ? "mourn" : "wave", 990 + index*13)
        case .birth, .adoption:
            play(index == 0 ? "teach" : "wave", 688 + index*18)
            play(index == 0 ? "give" : "bow", 858 + index*12)
            play(index == 0 ? "bow" : "wave", 1016 - index*10)
        case .stroll, .visit, .courtship, .arrival:
            play("wave", 681 + index*19)
            if scene.occasion == .courtship && principal { play("give", 870) }
            else if index == 0 { play("teach", 823) }
            play(index == 0 ? "bow" : "wave", 1002 - index*13)
        }
        until(1140, "stand", lead)
        until(1170, lead ? "stand" : "turn", lead)
        until(exit, "walk", true)
        until(1800, "outside", true)
        return result!
    }
}
