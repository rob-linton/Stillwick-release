import AppKit
import Darwin

/// The three directories must already exist on the same volume. Each
/// exchange preserves both copies. Undo earlier exchanges on failure.
enum BundleExchange {
    static func swap(_ paths: [(String, String)]) throws {
        var completed = [(String, String)]()
        for (source, destination) in paths {
            guard renamex_np(source, destination, UInt32(RENAME_SWAP)) == 0 else {
                let failure = errno
                for (old, new) in completed.reversed() {
                    guard renamex_np(old, new, UInt32(RENAME_SWAP)) == 0 else {
                        throw Failure.rollback
                    }
                }
                throw Failure.exchange(failure)
            }
            completed.append((source, destination))
        }
    }

    enum Failure: Error { case rollback, exchange(Int32), busy, owner, arguments }
}

@main @MainActor
enum PairHost {
    typealias Failure = BundleExchange.Failure

    static func idle() throws {
        guard let session = CGSessionCopyCurrentDictionary() as? [String: Any],
              session["CGSSessionScreenIsLocked"] as? Bool != true,
              session[kCGSessionOnConsoleKey] as? Bool == true,
              !NSScreen.screens.isEmpty else { throw Failure.busy }
        // A hot corner can play through the extension alone. Never
        // terminate an OS host or swap its resources while it is loaded.
        let hosts = ["com.apple.ScreenSaver.Engine", "com.apple.ScreenSaver.Engine.legacyScreenSaver"]
        for id in hosts where !NSRunningApplication.runningApplications(withBundleIdentifier: id).isEmpty {
            throw Failure.busy
        }
    }

    static func run() throws {
        let args = CommandLine.arguments
        guard args.count >= 2 else { throw Failure.arguments }
        if args[1] == "test" {
            try testExchange()
            return
        }
        let owners = NSRunningApplication.runningApplications(withBundleIdentifier: "com.rob-linton.stillwick.desktop")
            .filter { !$0.isTerminated }
        if args[1] == "owner" || args[1] == "stop" {
            guard args.count == 4, owners.count == 1, let app = owners.first, app.isFinishedLaunching,
                  app.bundleURL?.standardizedFileURL.path == args[2],
                  app.processIdentifier == Int32(args[3]) else { throw Failure.owner }
            if args[1] == "owner" { return }
            try idle()
            guard app.terminate() else { throw Failure.owner }
            let limit = Date().addingTimeInterval(20)
            while !app.isTerminated && Date() < limit {
                RunLoop.main.run(until: Date().addingTimeInterval(0.1))
            }
            guard app.isTerminated else { throw Failure.owner }
            return
        }
        try idle()
        if args[1] == "idle" { return }
        guard args[1] == "swap", args.count == 8, owners.isEmpty else { throw Failure.arguments }
        try BundleExchange.swap([2, 4, 6].map { (args[$0], args[$0 + 1]) })
    }

    static func main() {
        do { try run() }
        catch {
            if case Failure.rollback = error {
                fputs("Incomplete rollback. Preserve all bundles and inspect the private release record.\n", stderr)
                exit(3)
            }
            fputs("Stillwick host check failed (\(error)).\n", stderr)
            exit(2)
        }
    }

    /// Verify success and every partial-failure position on temporary
    /// directories. Never look up a running process or a village in this mode.
    static func testExchange() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: root) }
        let paths = (0..<6).map { root.appendingPathComponent(String($0)) }
        for path in paths {
            try fm.createDirectory(at: path, withIntermediateDirectories: false)
            try Data().write(to: path.appendingPathComponent(path.lastPathComponent))
        }
        let pairs = [0, 2, 4].map { (paths[$0].path, paths[$0 + 1].path) }
        for i in pairs.indices {
            var invalid = pairs
            invalid[i].0 += "-missing"
            do { try BundleExchange.swap(invalid); throw Failure.arguments }
            catch Failure.exchange { }
            for path in paths {
                precondition(fm.fileExists(atPath: path.appendingPathComponent(path.lastPathComponent).path))
            }
        }
        try BundleExchange.swap(pairs)
        for (i, path) in paths.enumerated() {
            precondition(fm.fileExists(atPath: path.appendingPathComponent(String(i ^ 1)).path))
        }
        print("Bundle exchanges and three rollback positions passed")
    }
}
