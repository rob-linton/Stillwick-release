import AppKit

/// One small illustration tied to the lifetime of this booking. The
/// existing village clock provides the posting tick and end of scene.
@MainActor final class AssemblyVenue {
    let stage = CALayer()
    private let furniture = CALayer(), paper = CALayer()
    private let cups = [CALayer(), CALayer()]
    private let previous = CALayer()
    private var field: FieldInstruments?
    private var instrument: EncounterInstrument?
    private var playing = false

    init() {
        stage.name = "Stillwick.Assembly"
        stage.isHidden = true
        furniture.anchorPoint = CGPoint(x: 0.5, y: 0)
        paper.name = "Stillwick.Posted"
        paper.anchorPoint = CGPoint(x: 0.5, y: 0.84)
        for layer in [furniture, paper] + cups { stage.addSublayer(layer) }
    }

    func clear() {
        playing = false
        stage.isHidden = true
        stage.removeAllAnimations()
        instrument?.clear()
        instrument = nil
        field?.clear()
        field = nil
        previous.contents = nil
        previous.removeFromSuperlayer()
        for layer in [furniture, paper] + cups {
            layer.contents = nil
            layer.removeAllAnimations()
        }
    }

    func show(_ march: FamilyMarch, meeting: AssemblyCall, at tick: Int, moving: Bool) {
        let board = meeting.occasion == .notice
        guard board || meeting.occasion == .council else { return }
        let offset = tick - meeting.start
        paper.isHidden = !board || offset < NeighbourShift.midpoint
        if playing && moving { return }
        playing = moving
        let mark = march.lane.counter
        let unit = mark.height / 200
        let base = StreetJourney.size(for: march.scene.panel).height - mark.y
        stage.isHidden = false
        stage.zPosition = march.lane.z - 0.02
        stage.removeAllAnimations()
        stage.opacity = Float(min(1, Double(min(offset, NeighbourShift.duration - offset))/90))
        let size = board ? AssemblyBoard.size : AssemblyTable.size
        furniture.position = CGPoint(x: mark.x, y: base)
        furniture.bounds = CGRect(x: 0, y: 0, width: size.width*unit, height: size.height*unit)
        if furniture.contents == nil {
            furniture.contents = board ? AssemblyBoard.drawing() : AssemblyTable.drawing(meeting.policy)
        }
        // An offscreen or paused view uses the exact pose with no jobs.
        let u = Double(offset) / Double(NeighbourShift.duration)
        func fade(_ layer: CALayer, values: [Double], times: [NSNumber]? = nil) {
            guard moving else { return }
            let key = CAKeyframeAnimation(keyPath: "opacity")
            key.values = values
            key.keyTimes = times
            key.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil)
            key.duration = Double(NeighbourShift.duration)/Double(VillageClock.rate)
            key.timeOffset = u * key.duration
            key.fillMode = .forwards
            key.isRemovedOnCompletion = false
            key.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 30, preferred: 24)
            layer.add(key, forKey: "opacity")
        }
        fade(stage, values: [0,1,1,0], times: [0,0.05,0.95,1])
        if board {
            if paper.contents == nil { paper.contents = AssemblyPaper.drawing(meeting) }
            paper.bounds = CGRect(x: 0, y: 0, width: unit*48, height: unit*48)
            paper.position = CGPoint(x: mark.x, y: base + 102*unit)
            if meeting.fieldwork?.kind == .correction && previous.contents == nil {
                previous.contents = FieldPaper.oldAgenda(meeting.policy)
                previous.anchorPoint = paper.anchorPoint
                previous.bounds = paper.bounds
                previous.position = paper.position
                stage.insertSublayer(previous, below: paper)
            }
        } else {
            if let detail = meeting.fieldwork {
                if field == nil {
                    let tools = FieldInstruments(detail, policy: meeting.policy)
                    stage.addSublayer(tools.stage)
                    field = tools
                }
                field?.show(at: CGPoint(x: mark.x, y: base + 89*unit), scale: unit,
                            facing: march.lane.approach, offset: offset, moving: moving)
            } else if let detail = meeting.encounter {
                if instrument == nil {
                    let tools = EncounterInstrument(detail, policy: meeting.policy)
                    stage.addSublayer(tools.stage)
                    instrument = tools
                }
                instrument?.show(at: CGPoint(x: mark.x, y: base + 89*unit), scale: unit,
                                 facing: march.lane.approach, offset: offset, moving: moving)
            }
            for (index, cup) in cups.enumerated() {
                cup.removeAllAnimations()
                cup.position = CGPoint(x: mark.x + (index == 0 ? -45 : 45)*unit, y: base + 110*unit)
                cup.bounds = CGRect(x: 0, y: 0, width: 16*unit, height: 30*unit)
                if cup.contents == nil { cup.contents = AssemblyTable.steam() }
                func heat(_ t: Double) -> Double {
                    0.56 + 0.17 * sin(2 * .pi * t * 13 + Double(index)) + 0.19 * cos(2 * .pi * t * 9)
                }
                cup.opacity = Float(heat(u))
                fade(cup, values: (0...180).map { heat(Double($0)/180) })
            }
        }
    }
}
