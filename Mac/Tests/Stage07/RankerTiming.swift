import Foundation

/// Developer-only measurements. A fresh executable makes one decision
/// with the same candidates on each first-use trial. The standalone
/// executable never launches the app, the worker or a screen saver.
enum RankerTiming {
    static func first(count: Int) {
        let result = measure(guests(0, count))
        print(result.ns, result.winner)
    }

    private static func guests(_ n: Int, _ count: Int) -> [TeaFeatures] {
        let pair = RankerHistory(topic: RankerHistory.Topic.allCases[n%3], number: n%24)
        return (0..<count).map { pair.guest($0, incident: n%count) }
    }

    @inline(never)
    private static func measure(_ choices: [TeaFeatures]) -> (ns: UInt64, winner: Int) {
        let start = DispatchTime.now().uptimeNanoseconds
        var best = -Double.infinity, winner = -1
        for (i, guest) in choices.enumerated() {
            let score = TeaRanker.score(guest)
            if score > best { best = score; winner = i }
        }
        return (DispatchTime.now().uptimeNanoseconds - start, winner)
    }

    static func run() throws {
        for size in [4, 5] { try run(size) }
    }

    private static func run(_ count: Int) throws {
        var startup = [UInt64](), cold = [UInt64](), warm = [UInt64]()
        let expected = measure(guests(0, count)).winner
        for _ in 0..<20 {
            let process = Process(), output = Pipe()
            process.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
            process.arguments = ["--first", String(count)]
            process.standardOutput = output
            let start = DispatchTime.now().uptimeNanoseconds
            try process.run()
            let data = output.fileHandleForReading.readDataToEndOfFile()
            startup.append(DispatchTime.now().uptimeNanoseconds-start)
            process.waitUntilExit()
            precondition(process.terminationStatus == 0)
            let fields = String(decoding: data, as: UTF8.self).split(whereSeparator: \.isWhitespace)
            precondition(fields.count == 2 && Int(fields[1]) == expected)
            cold.append(UInt64(fields[0])!)
        }
        for n in 0..<100 {
            let result = measure(guests(n, count))
            precondition((0..<count).contains(result.winner))
            warm.append(result.ns)
        }
        func report(_ name: String, _ times: [UInt64]) {
            let sorted = times.sorted()
            print(name, "n", times.count, "p50 / p95 / max (ns)",
                  sorted[times.count/2-1], sorted[95*times.count/100-1], sorted.last!)
        }
        print("Candidates per decision", count)
        report("Parent launch through pipe EOF", startup)
        report("Child first scores and selection", cold)
        report("Warm scores and selection", warm)
    }
}
