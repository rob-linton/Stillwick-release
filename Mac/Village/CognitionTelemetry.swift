import Foundation

enum CognitionTask: String, Codable, Sendable {
    case resident, community, forecast, evaluation, memory
}

/// Display-only facts from this companion session. Never record transcripts,
/// private beliefs, identifiers or clock samples in the performance stream.
struct CognitionTelemetry: Codable, Equatable, Sendable {
    let subject: String
    let status: String
    let pending: Int
    let runs: Int
    let activePercent: Int
    let ageSeconds: Int?
    var task: CognitionTask? = nil

    var comparisons: Int? = nil
    var research: ResearchProgress? = nil

    var valid: Bool {
        (0...33_554_432).contains(comparisons ?? 0) && research?.valid != false && [subject, status].allSatisfy {
            $0.utf8.count <= 80 && $0.rangeOfCharacter(from: .controlCharacters.union(.newlines)) == nil
        } && (0...1024).contains(pending) && (0...100_000).contains(runs)
          && (0...100).contains(activePercent) && (0...1_000_000_000).contains(ageSeconds ?? 0)
    }
}
