import Darwin
import Foundation

@main
struct FileTests {
    static func rejected<T>(_ operation: @autoclosure () throws -> T,
                            line: UInt = #line) {
        do {
            _ = try operation()
            preconditionFailure("Unsafe handoff accepted", line: line)
        } catch {}
    }

    static func main() throws {
        let fm = FileManager.default
        let scratch = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: scratch, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: scratch) }
        let root = scratch.appendingPathComponent("Stillwick")
        let folder = root.appendingPathComponent("Presentation")
        let path = folder.appendingPathComponent("Scene.json")
        let file = SceneFile(support: root)
        let state = VillageState(seed: 42, streets: [.east, .west])
        let ticket = UUID()
        let scene = SceneEnvelope(ticket: ticket, issued: 100, streets: [.west], state: state)
        func read() throws -> SceneEnvelope { try file.read(ticket: ticket, now: 100) }
        rejected(try read())
        precondition(!fm.fileExists(atPath: root.path))

        for bits in [0, 1, 2, 3, 5, 6, 7] {
            let sample = SceneEnvelope(ticket: ticket, issued: 100,
                                       streets: District(rawValue: bits), state: state)
            try file.publish(sample)
            let copy = try read()
            precondition(copy == sample)
        }
        for (url, mode) in [(folder, 0o700), (path, 0o600)] {
            var info = stat()
            precondition(lstat(url.path, &info) == 0 && info.st_uid == getuid())
            precondition(info.st_mode & 0o7777 == mode)
        }

        // A reader that already opened the old inode still has its entire scene.
        let previous = try read()
        let handle = try FileHandle(forReadingFrom: path)
        try file.publish(scene)
        let held = try JSONDecoder().decode(SceneEnvelope.self, from: handle.readToEnd()!)
        try handle.close()
        let current = try file.read(ticket: ticket, now: 101.8)
        let names = try fm.contentsOfDirectory(atPath: folder.path)
        precondition(previous == held && held != current && current == scene && names == ["Scene.json"])
        rejected(try file.read(ticket: UUID(), now: 100))
        for now in [99.999, 101.801, .infinity, .nan] {
            rejected(try file.read(ticket: ticket, now: now))
        }

        func replaceBytes(_ bytes: Data) throws {
            let writer = try FileHandle(forWritingTo: path)
            try writer.truncate(atOffset: 0)
            try writer.write(contentsOf: bytes)
            try writer.close()
        }
        let encoded = try JSONEncoder().encode(scene)
        for bytes in [Data(), encoded.dropLast(), Data("{}".utf8)] {
            try replaceBytes(bytes)
            rejected(try read())
        }
        // Valid JSON at both lengths ensures that the size cap is what rejects it.
        var padded = encoded + Data(repeating: 32, count: VillageState.byteLimit + 4096 - encoded.count)
        try replaceBytes(padded)
        let exact = try read()
        precondition(exact == scene)
        padded.append(32)
        try replaceBytes(padded)
        rejected(try read())

        for bits in [-1, 4, 8, Int.max] {
            let bad = SceneEnvelope(ticket: ticket, issued: 100,
                                    streets: District(rawValue: bits), state: state)
            rejected(try file.publish(bad))
            try replaceBytes(JSONEncoder().encode(bad))
            rejected(try read())
        }
        for key in ["schema", "artwork", "elapsed"] {
            var object = try JSONSerialization.jsonObject(with: encoded) as! [String: Any]
            if key == "elapsed" {
                var invalid = object["state"] as! [String: Any]
                invalid[key] = -1
                object["state"] = invalid
            } else { object[key] = -1 }
            let bytes = try JSONSerialization.data(withJSONObject: object)
            let bad = try JSONDecoder().decode(SceneEnvelope.self, from: bytes)
            rejected(try file.publish(bad))
            try replaceBytes(bytes)
            rejected(try read())
        }
        try file.publish(scene)

        func unsafePath() {
            rejected(try read())
            rejected(try file.publish(scene))
        }
        let moved = scratch.appendingPathComponent("Original")
        for url in [path, folder, root] {
            let mode: mode_t = url == path ? 0o600 : 0o700
            let unsafe: mode_t = url == root ? 0o022 : 0o044
            precondition(chmod(url.path, mode | unsafe) == 0)
            unsafePath()
            precondition(chmod(url.path, mode) == 0)
            try fm.moveItem(at: url, to: moved)
            try fm.createSymbolicLink(at: url, withDestinationURL: moved)
            unsafePath()
            try fm.removeItem(at: url)
            try fm.moveItem(at: moved, to: url)
        }
        try fm.linkItem(at: path, to: moved)
        unsafePath()
        try fm.removeItem(at: moved)
        let restored = try read()
        precondition(restored == scene)
        try fm.removeItem(at: path)
        precondition(mkfifo(path.path, 0o600) == 0)
        unsafePath()
        print("Atomic scene replacement, deadlines, size, schema, district, state and path checks passed")
    }
}
