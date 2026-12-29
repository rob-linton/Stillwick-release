import Foundation

/// The cat has its own rhythm, independent of the bread round. One complete
/// excursion along the bakery wall ends where the next can begin.
enum Calico {
    static let period = 90 * 60
    static func actions(seed: UInt64, lap: Int) -> [Gesture] {
        var random = VillageRandom(seed: seed &+ UInt64(lap))
        var list = [Gesture]()
        var start = 0, x = CGFloat(315), facing = CGFloat(1)
        func play(_ clip: String, _ length: Int, _ stride: CGFloat = 0) {
            guard length > 0 else { return }
            list.append(Gesture(clip: clip, start: start, length: length,
                                x: x, facing: facing, distance: stride * facing))
            start += length
            x += stride * facing
            if clip == "turn" { facing *= -1 }
        }
        func cross() {
            play("rise", 48)
            play("walk", 120, 64)
            play("sit", 48)
        }
        func watch(until tick: Int) {
            while tick - start >= 240 { play("watch",240) }
            play("rest",tick - start)
        }
        watch(until: 450)
        play("startle",96)
        if random.choose(2) == 1 { play("groom",180) }
        cross()
        watch(until: 1185)
        play("startle",96)
        play("turn",72)
        if random.choose(2) == 1 { play("groom",180) }
        play("lie",84)
        play("nap",240 * (5 + random.choose(7)))
        play("wake",84)
        cross()
        play("turn",72)
        play("groom",180)
        watch(until: period)
        return list
    }
}
