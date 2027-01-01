import Foundation

/// User-installed assets stay outside the app bundle and the village archive.
/// The companion is the only process which has an inference entry point.
enum LanguageMode: String, CaseIterable {
    case automatic, full, compact, off
    var title: String {
        switch self {
        case .automatic: return "Automatic"
        case .full: return "Qwen3 14B"
        case .compact: return "Qwen3 8B"
        case .off: return "Off"
        }
    }
}

struct LanguageModel: Sendable {
    let size: Int
    let python: URL
    let script: URL
    let weights: URL
    var name: String { "Qwen3 \(size)B" }

    static var root: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/StillwickModels")
    }

    static func installed(_ mode: LanguageMode, script: URL? = Bundle.main.url(forResource: "infer",
                          withExtension: "py", subdirectory: "Language")) -> Self? {
        let file = FileManager.default
        let python = root.appendingPathComponent("mlx/bin/python")
        guard let script, file.isReadableFile(atPath: script.path),
              ["dialogue.py", "forecast.py", "civic.py", "policy.py"].allSatisfy({
                  file.isReadableFile(atPath: script.deletingLastPathComponent().appendingPathComponent($0).path)
              }),
              file.isExecutableFile(atPath: python.path) else { return nil }
        let gib = ProcessInfo.processInfo.physicalMemory >> 30
        for size in [14, 8] where mode == .automatic || mode == (size == 14 ? .full : .compact) {
            guard gib >= (size == 14 ? 32 : 16) else { continue }
            let weights = root.appendingPathComponent("Qwen3-\(size)B-4bit")
            let shards = size == 14 ? ["model-00001-of-00002.safetensors", "model-00002-of-00002.safetensors"]
                                    : ["model.safetensors"]
            let required = shards + ["config.json", "tokenizer.json", "tokenizer_config.json", "model.safetensors.index.json"]
            guard required.allSatisfy({ file.isReadableFile(atPath: weights.appendingPathComponent($0).path) }) else { continue }
            return Self(size: size, python: python, script: script, weights: weights)
        }
        return nil
    }
}
