import AppKit

extension FeedChecks {
    /// An unshown window gives Core Animation a real presentation tree.
    /// Advance the parent clock by hand so even a busy Mac samples the
    /// same instants. No timer or screen capture is involved.
    static func checkSweep(capture: ((CALayer) -> Void)? = nil) {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let bounds = CGRect(x: 0, y: 0, width: 1024, height: 768)
        let window = NSWindow(contentRect: bounds, styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        defer { window.close() }
        let view = NSView(frame: bounds)
        let parent = CALayer()
        parent.speed = 0
        parent.timeOffset = 1
        view.layer = parent
        view.wantsLayer = true
        window.contentView = view
        window.displayIfNeeded()

        func find(_ name: String, in layer: CALayer) -> CALayer? {
            if layer.name == name { return layer }
            for child in layer.sublayers ?? [] {
                if let found = find(name, in: child) { return found }
            }
            return nil
        }
        func advance(to time: Double) {
            parent.timeOffset = time
            CATransaction.flush()
        }
        let meter = FeedPerformance()
        func send(_ reading: AIReading) {
            meter.update(reading, besideScroll: false, on: parent)
            CATransaction.flush()
        }
        // Recorded Metal timings and CPU progress from a planner replay.
        let times = [29, 1416, 37, 36, 519, 25]
        let futures = [1280, 2735, 4200, 5625, 6980, 0]
        func reading(_ i: Int) -> AIReading {
            let gpu = AIGPUReading(microseconds: times[i], goalPercent: 62, batch: i + 1, revision: 25)
            if futures[i] == 0 {
                return AIReading(enabled: true, microseconds: 2_950_000, futures: 8190, gpu: gpu)
            }
            return AIReading(enabled: true, microseconds: nil, gpu: gpu, searching: true, liveFutures: futures[i])
        }
        send(reading(0))
        advance(to: 1.5)
        let needle = find("Stillwick.Needle", in: parent)!
        let arc = find("Stillwick.Arc", in: parent) as! CAShapeLayer
        let rotation = "transform.rotation.z"
        func angle(_ layer: CALayer) -> Double {
            (layer.value(forKeyPath: rotation) as! NSNumber).doubleValue
        }
        let reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        var transitions = 0
        for i in times.indices {
            let start = parent.timeOffset
            let origin = angle(needle), base = Double(arc.strokeEnd)
            send(reading(i))
            let delta = angle(needle) - origin, span = Double(arc.strokeEnd) - base
            if i > 0 { precondition(abs(span) <= 1.0 / 16) }
            let sweeping = i > 0 && !reduced && abs(delta) > 0.002
            if sweeping {
                let turn = needle.animation(forKey: rotation)!
                let fill = arc.animation(forKey: "strokeEnd")!
                precondition(turn.duration == fill.duration && turn.duration == FeedSweep.duration)
                transitions += 1
            } else if reduced {
                precondition(needle.animation(forKey: rotation) == nil && arc.animation(forKey: "strokeEnd") == nil)
            }
            var prior = -0.001, intermediate = 0
            for frame in 0..<15 {
                advance(to: start + Double(frame) / 30)
                capture?(parent.presentation()!)
                guard sweeping else { continue }
                let progress = (angle(needle.presentation()!) - origin) / delta
                let coverage = (Double(arc.presentation()!.strokeEnd) - base) / span
                precondition(abs(progress - coverage) < 0.005)
                precondition(progress + 0.0001 >= prior && progress <= 1.001)
                if (0.01...0.99).contains(progress) { intermediate += 1 }
                prior = progress
            }
            if sweeping { precondition(intermediate >= 5) }
            advance(to: start + 0.5)
            precondition(abs(angle(needle.presentation()!) - angle(needle)) < 0.001)
            precondition(abs(arc.presentation()!.strokeEnd - arc.strokeEnd) < 0.001)
        }
        if !reduced {
            precondition(transitions >= 4)
            // Reverse before the first transition finishes. Both strokes
            // must begin the return trip at their visible position.
            send(reading(1))
            advance(to: parent.timeOffset + 0.15)
            let mid = angle(needle.presentation()!), fill = arc.presentation()!.strokeEnd
            send(reading(2))
            precondition(abs(angle(needle.presentation()!) - mid) < 0.005)
            precondition(abs(arc.presentation()!.strokeEnd - fill) < 0.005)
        }
        meter.remove()
        precondition(!meter.visible && find("Stillwick.Needle", in: parent) == nil)
        print("Meter sweep checked", transitions, "transitions at 30 Hz, Reduce Motion", reduced)
    }
}
