import SwiftUI
import ImageIO

/// These values exercise long titles, large readings and a grid reused
/// at three horizons. They are layout fixtures, not benchmark results.
@MainActor
enum CommunityFixtures {
    static func checks() -> PolicyEvidence {
        var paths = [PolicyPath(rule: nil), PolicyPath(rule: .festival), PolicyPath(rule: .festival, condition: .winter)]
        for i in paths.indices {
            paths[i].days = (1...14).map { day in
                PolicyPath.Day(closed: 5 - i, finished: day % 3 == 0 ? 1 : 0,
                               homes: 8, struggling: day % 4)
            }
        }
        let runs = [1048576, 0, 131072, 0, 0, 262144, 0, 0, 524288, 0]
        let data = PolicyEvidence(paths: paths, totals: Array(repeating: runs, count: paths.count))!
        precondition(data.comparisons == 3145728)
        let row = data.rows[2]
        let day3 = JournalForecastPath(row: row, days: 3)
        let day7 = JournalForecastPath(row: row, days: 7)
        let day14 = JournalForecastPath(row: row, days: 14)
        precondition(day3.strain == "12.5%" && day7.strain == "25.0%" && day14.strain == "50.0%")
        precondition(day3.homes == 3 && day7.homes == 3 && day14.homes == 2)
        precondition(day14.hours == "21.0" && day14.jobs == 4 && day7.hours == "10.5")
        precondition(day3.condition == CouncilCondition.winter.title && day7.description.contains("households short"))
        let old = PolicyEvidence.Row(policy: nil, closed: 13, finished: 1, strained: 65536)
        let first = JournalForecastPath(row: old, days: 3)
        precondition(first.homes == nil && first.hours == "6.5" && first.strain == "25.0%")
        checkMeter(data.comparisons)
        print("Legacy receipt, terms, days 3/7/14, homes, case counts and Meter layouts passed")
        return data
    }

    static func forecasts(_ evidence: PolicyEvidence, in directory: URL, prefix: String) {
        for days in [3, 7, 14] {
            print("Drawing forecast at", days, "days")
            let chart = JournalPolicyForecast(evidence: evidence, days: days)
            save(panel(chart, width: 480), prefix + String(days), directory)
        }
    }

    static func render(_ evidence: PolicyEvidence, in directory: URL, cards: [FeedChange]) {
        forecasts(evidence, in: directory, prefix: "Forecast")
        let speaker = PlacePerson(id: 0, look: 0)
        var term = CouncilTerm(policy: .festival, sponsor: speaker, started: 1024, reviewDay: 4,
                               supporters: [speaker], opponents: [], target: 2, id: 1, hasModel: true)
        term.projection = CouncilProjection(tick: 1000, evidence: evidence, policy: .festival)
        var observed = ForecastReview(term)!
        precondition(observed.report == nil)
        observed.samples = 336
        observed.closed = 30
        observed.jobs = 3
        observed.readings = [.init(closed: 13, jobs: 1), .init(closed: 30, jobs: 3)]
        precondition(observed.valid(through: 1000 + 336 * NeighbourShift.midpoint))
        let archive = JournalPolicyArchive(lessons: [], forecasts: [observed])
        save(panel(archive, width: 480), "Observation", directory)
        let reading = sample(evidence.comparisons)
        save(panel(JournalLanguage(reading: .constant(reading)), width: 820), "ModelReadings", directory)
        save(column(reading.reading, cards: cards), "ModelAndBanners", directory)
    }

    private static func panel<V: View>(_ content: V, width: CGFloat) -> CGImage {
        let view = VStack(spacing: 0) { content }
            .frame(width: width).padding(8)
            .foregroundStyle(JournalInk.indigo).background(JournalInk.paper)
            .tint(JournalInk.pine).environment(\.colorScheme, .light)
        let host = NSHostingView(rootView: view)
        let frame = NSRect(origin: .zero, size: host.fittingSize)
        let window = NSWindow(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        window.displayIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
        host.layoutSubtreeIfNeeded()
        precondition(host.bounds.width == width + 16 && host.bounds.height > 50)
        let pixels = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
        host.cacheDisplay(in: host.bounds, to: pixels)
        let result = pixels.cgImage!
        window.close()
        return result
    }

    private static func save(_ image: CGImage, _ title: String, _ directory: URL) {
        let url = directory.appendingPathComponent(title + ".png")
        let destination = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        precondition(CGImageDestinationFinalize(destination))
    }
}
