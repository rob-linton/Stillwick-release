@main
struct MovieProgressTests {
    static func main() {
        var watch = MovieProgress()
        watch.begin(at: 12_000)
        precondition(!watch.due(at: 12_059) && watch.due(at: 12_060))
        for i in 1...100 {
            let tick = 12_000 + 60 * i
            precondition(watch.due(at: tick))
            precondition(watch.observe(at: tick, seconds: Double(i % 45), failed: false) == .continuePlaying)
        }
        precondition(watch.observe(at: 18_060, seconds: 10, failed: false) == .continuePlaying)
        precondition(watch.observe(at: 18_120, seconds: 10, failed: false) == .continuePlaying)
        precondition(watch.observe(at: 18_180, seconds: 10, failed: false) == .rebuild)
        watch.begin(at: 18_182)
        precondition(watch.observe(at: 18_242, seconds: 13.9, failed: false) == .continuePlaying)
        precondition(watch.observe(at: 18_302, seconds: 14.9, failed: true) == .stop)
        watch = MovieProgress()
        watch.begin(at: 20)
        precondition(watch.observe(at: 80, seconds: nil, failed: false) == .continuePlaying)
        precondition(watch.observe(at: 140, seconds: .nan, failed: false) == .continuePlaying)
        precondition(watch.observe(at: 200, seconds: nil, failed: false) == .rebuild)
        precondition(watch.observe(at: 380, seconds: .infinity, failed: false) == .stop)
        print("Film loop, startup grace, bounded decoder recovery and silent fallback passed")
    }
}
