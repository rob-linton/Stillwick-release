import Foundation

struct StudyFailure: Error, CustomStringConvertible {
    let description: String
    init(_ description: String) { self.description = description }
}

enum Policy: String, Codable, CaseIterable {
    case rules, reflections, society
}

struct StudyDesign {
    static let usage = """
    bash Mac/Research/run.sh [--days N] [--seeds 71,142,213] [--json] [--verify]
    bash Mac/Research/run.sh --mlx 8|14 [--requests N] [--days N] [--seeds 71] [--json]

    Fixtures default to 30 watched days and three seeds. --verify repeats each arm.
    MLX defaults to 2 days and 2 social turns per active arm for seed 71.
    Only the optional MLX trial needs a local model and external power.
    """
    let days: Int
    let seeds: [UInt64]
    let size: Int?
    let limit: Int?
    let json, verify: Bool

    init(_ arguments: [String]) throws {
        var values = [String: String](), flags = Set<String>()
        var words = arguments.makeIterator()
        let invalid = StudyFailure(Self.usage)
        while let word = words.next() {
            guard flags.insert(word).inserted else { throw invalid }
            switch word {
            case "--verify", "--json": continue
            case "--days", "--seeds", "--mlx", "--requests":
                guard let value = words.next() else { throw invalid }
                values[word] = value
            default: throw invalid
            }
        }
        json = flags.contains("--json")
        verify = flags.contains("--verify")
        if let model = values["--mlx"] {
            guard ["8", "14"].contains(model), !verify,
                  let n = Int(values["--requests"] ?? "2"), (1...1000).contains(n) else { throw invalid }
            size = Int(model)
            limit = n
        } else {
            guard values["--requests"] == nil else { throw invalid }
            size = nil
            limit = nil
        }
        guard let n = Int(values["--days"] ?? (size == nil ? "30" : "2")), (1...1000).contains(n)
        else { throw invalid }
        days = n
        let list = values["--seeds"] ?? (size == nil ? "71,142,213" : "71")
        seeds = try list.split(separator: ",", omittingEmptySubsequences: false).map {
            guard let v = UInt64($0), v > 0 else { throw invalid }
            return v
        }
        guard (1...16).contains(seeds.count), Set(seeds).count == seeds.count else { throw invalid }
    }
}
