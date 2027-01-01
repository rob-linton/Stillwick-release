import Foundation

struct StudyFailure: Error, CustomStringConvertible {
    let description: String
    init(_ description: String) { self.description = description }
}

enum Policy: String, Codable, CaseIterable {
    case rules, reflections, society, adaptive, projects, memory, governance

    case beliefs, persuasion, amendments, history, compromise

    case reflection, archive, alternatives, inquiries, expertise, research

    var publicWork: Bool { self == .projects || mode != .off }
    var learning: Bool { self == .adaptive || publicWork }
    var mode: CouncilMode {
        CouncilMode(rawValue: rawValue) ?? .off
    }
    var initiative: Bool { self == .society || learning }
}

struct StudyDesign {
    static let usage = """
    bash Mac/Research/run.sh [--days N] [--seeds 71,142,213] [--json] [--verify] [--projects | --governance | --compromise | --review]
        [--turns-per-slot 1|2|3] [--shortage-days N]
    bash Mac/Research/run.sh --mlx 8|14 [--projects | --governance | --compromise | --review] [--requests N] [--days N] [--seeds 71] [--json]

    Fixtures default to 30 watched days and three seeds. --verify repeats each arm.
    --projects adds a fifth arm with resident proposals and observes all sites in every arm.
    --governance adds projects, public memory and resident government to the original four arms.
    --compromise adds belief, persuasion, amendment, memory transmission and combined arms.
    --review compares governance, compromise, five separate mechanisms and combined research.
    --turns-per-slot permits extra decisions for the adaptive and projects fixtures.
    --shortage-days removes savings and reserves before wages on the first N fixture days.
    MLX defaults to 2 days and 2 social turns per active arm for seed 71.
    Only the optional MLX trial needs a local model and external power.
    """
    let days, turnsPerSlot, shortageDays: Int
    let seeds: [UInt64]
    let size: Int?
    let limit: Int?
    let json, verify, projects, governance, compromise, review: Bool

    init(_ arguments: [String]) throws {
        var values = [String: String](), flags = Set<String>()
        var words = arguments.makeIterator()
        let invalid = StudyFailure(Self.usage)
        while let word = words.next() {
            guard flags.insert(word).inserted else { throw invalid }
            switch word {
            case "--verify", "--json", "--projects", "--governance", "--compromise", "--review": continue
            case "--days", "--seeds", "--mlx", "--requests", "--turns-per-slot", "--shortage-days":
                guard let value = words.next() else { throw invalid }
                values[word] = value
            default: throw invalid
            }
        }
        json = flags.contains("--json")
        verify = flags.contains("--verify")
        review = flags.contains("--review")
        guard !review || !flags.contains("--compromise") else { throw invalid }
        compromise = review || flags.contains("--compromise")
        guard !compromise || !flags.contains("--governance") else { throw invalid }
        governance = compromise || flags.contains("--governance")
        guard !governance || !flags.contains("--projects") else { throw invalid }
        projects = governance || flags.contains("--projects")
        if let model = values["--mlx"] {
            guard ["8", "14"].contains(model), !verify,
                  values["--turns-per-slot"] == nil, values["--shortage-days"] == nil,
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
        guard let turns = Int(values["--turns-per-slot"] ?? "1"), (1...CognitionRecord.maximumPerSlot).contains(turns),
              let shortage = Int(values["--shortage-days"] ?? "0"), (0..<days).contains(shortage) else { throw invalid }
        turnsPerSlot = turns
        shortageDays = shortage
        let list = values["--seeds"] ?? (size == nil ? "71,142,213" : "71")
        seeds = try list.split(separator: ",", omittingEmptySubsequences: false).map {
            guard let v = UInt64($0), v > 0 else { throw invalid }
            return v
        }
        guard (1...16).contains(seeds.count), Set(seeds).count == seeds.count else { throw invalid }
    }
}
