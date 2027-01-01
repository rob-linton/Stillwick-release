import Foundation

/// Only accepted, bounded records ride on confirmations. Construct once
/// per new record, then reuse the exact payload if that pulse is repeated.
struct SceneReflection {
    private static let byteLimit = 6144
    let token: String

    init?(_ record: CognitionRecord) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        guard record.wireValid, let bytes = try? encoder.encode(record),
              bytes.count <= Self.byteLimit else { return nil }
        token = bytes.base64EncodedString()
    }

    static func read(_ token: Substring) -> CognitionRecord? {
        guard let bytes = Data(base64Encoded: String(token)), bytes.count <= byteLimit,
              let record = try? JSONDecoder().decode(CognitionRecord.self, from: bytes),
              let canonical = Self(record), canonical.token == token else { return nil }
        return record
    }
}

/// A public task heading and status can contain punctuation and accented
/// names. Keep both strings outside the token's dot and underscore grammar.
extension CognitionTelemetry {
    var sceneToken: String? {
        guard valid else { return nil }
        var fields = [String(pending), String(runs), String(activePercent),
                      ageSeconds.map(String.init) ?? "", Data(subject.utf8).base64EncodedString(),
                      Data(status.utf8).base64EncodedString()]
        if task != nil || comparisons != nil || research != nil { fields.append(task?.rawValue ?? "") }
        if comparisons != nil || research != nil { fields.append(comparisons.map(String.init) ?? "") }
        if let research, let index = ResearchProgress.stages.firstIndex(of: research.phase) {
            fields += [String(index), String(research.days), String(research.records)]
        }
        return fields.joined(separator: "_")
    }

    static func fromScene(_ token: Substring) -> Self? {
        let fields = token.split(separator: "_", omittingEmptySubsequences: false)
        func label(_ field: Substring) -> String? {
            guard let bytes = Data(base64Encoded: String(field)) else { return nil }
            return String(data: bytes, encoding: .utf8)
        }
        let task = fields.count >= 7 ? CognitionTask(rawValue: String(fields[6])) : nil
        let comparisons = fields.count >= 8 ? Int(fields[7]) : nil
        var research: ResearchProgress?
        if fields.count == 11 {
            guard let index = Int(fields[8]), ResearchProgress.stages.indices.contains(index),
                  let days = Int(fields[9]), let records = Int(fields[10]),
                  task != nil || fields[6].isEmpty, comparisons != nil || fields[7].isEmpty else { return nil }
            research = ResearchProgress(phase: ResearchProgress.stages[index], days: days, records: records)
            guard research?.valid == true else { return nil }
        }
        guard research != nil || fields.count == 6 || (fields.count == 7 && task != nil) ||
                (fields.count == 8 && comparisons != nil && (task != nil || fields[6].isEmpty)),
              let pending = Int(fields[0]), let runs = Int(fields[1]), let active = Int(fields[2]),
              let subject = label(fields[4]), let status = label(fields[5]) else { return nil }
        // AIReading checks canonical encoding of every field on receipt.
        return Self(subject: subject, status: status, pending: pending, runs: runs,
                    activePercent: active, ageSeconds: Int(fields[3]), task: task, comparisons: comparisons, research: research)
    }
}
