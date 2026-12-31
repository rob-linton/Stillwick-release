import Foundation

/// An isolated village and two private notification channels. No model
/// process, live village, hardware counters or installed host required.
@main @MainActor
enum ReflectionRelay {
    private static let streets = District([.market, .east])
    private static let invitation = Invitation(day: 1, guest: .baker, provider: TeaRanker.version, evidence: []).signal!

    static func main() {
        var town = VillageState(seed: 71, streets: streets)
        town.advance(NeighbourShift.midpoint + 10, streets: streets)
        let record = receipt(in: town)
        checkPackets(record)
        checkProjection(town)
        checkRelay(town, record)
        print("Reflection, clock drift, concurrent invitation, missing confirmation, hidden meter, telemetry and reopening passed")
    }

    private static func receipt(in town: VillageState) -> CognitionRecord {
        let opportunity = CognitionOpportunity.candidates(in: town).first!
        return opportunity.makeRecord(in: town, choice: 0, aim: .connect, model: "Qwen3 14B")!
    }

    private static func checkProjection(_ initial: VillageState) {
        var owner = VillageAgent(initial, streets: streets)
        owner.start(0, streets: streets)
        var early = owner, late = owner, expired = owner
        owner.update(0.5)
        let record = receipt(in: owner.state)
        precondition(owner.accept(record))
        early.projectReflection(record)
        early.projectReflection(record)
        precondition(early.state.reflections.isEmpty)
        early.update(0.5)
        precondition(early.state == owner.state)
        late.update(1)
        late.projectReflection(record)
        owner.update(1)
        precondition(late.state == owner.state)
        expired.update(2)
        expired.update(3)
        expired.projectReflection(record)
        precondition(expired.state.reflections.isEmpty)
    }

    private static func checkPackets(_ record: CognitionRecord) {
        let prefix = UUID().uuidString + ".\(UInt64.max)."
        let encoded = SceneReflection(record)!.token
        for body in ["r" + encoded, "\(invitation).r" + encoded] {
            let packet = SceneSignal(.ack, object: prefix + body)
            precondition(packet?.reflection == record)
            precondition(packet?.invitation == (body.hasPrefix("r") ? nil : invitation))
            for other: SceneSignal.Kind in [.pulse, .repeatAck, .performance] {
                precondition(SceneSignal(other, object: prefix + body) == nil)
            }
        }
        let noncanonical = (Data([32]) + Data(base64Encoded: encoded)!).base64EncodedString()
        for malformed in ["r", "r!", "re30=", "r" + noncanonical, "r" + encoded + ".r" + encoded,
                          "r" + encoded + ".10", ".r" + encoded, "r" + String(repeating: "A", count: 1028)] {
            precondition(SceneSignal(.ack, object: prefix + malformed) == nil)
        }

        let wide = String(repeating: "é", count: 40)
        let limits = CognitionTelemetry(subject: wide, status: wide, pending: 1024, runs: 100_000,
                                        activePercent: 100, ageSeconds: 1_000_000_000)
        let model = LanguageReading(model: "Qwen3 14B", phase: "thinking", input: 2048, output: 128,
                                    tenthsPerSecond: 9999, milliseconds: 60000, memoryMB: 99999, activeMB: 99999)
        let gpu = AIGPUReading(microseconds: 1_000_000, goalPercent: 100, batch: 30,
                               revision: 1_000_000_000_000 / NeighbourShift.midpoint)
        var maximum = AIReading(enabled: true, microseconds: 9_000_000, busyMicroseconds: 60_000_000,
                                futures: 8192, gpu: gpu, language: model, cognition: limits,
                                searching: true, liveFutures: 8192)
        for sample in [limits, CognitionTelemetry(subject: "", status: "Waiting…", pending: 0, runs: 0,
                                                   activePercent: 0, ageSeconds: nil)] {
            maximum.cognition = sample
            let packet = prefix + maximum.performanceToken!
            precondition(SceneSignal(.performance, object: packet)?.reading == maximum)
            precondition(SceneSignal(.ack, object: packet) == nil)
        }
        let badText = Data("line\nbreak".utf8).base64EncodedString()
        for malformed in ["0.c0_0_0___", "1.c0_0_0___!", "1.c0_0_0___/w==", "1.c01_0_0___", "1.c0_0_0_x__",
                          "1.c0_0_0___" + badText, "1.c1025_0_0___", "1.c0_100001_0___", "1.c0_0_101___",
                          "1.c0_0_0_-1__", "1.c0_0_0_1000000001__", "1.c0_0_0____", "1.c0_0_0___.s1"] {
            precondition(SceneSignal(.performance, object: prefix + malformed) == nil, malformed)
        }
    }

    private static func wait(_ ready: () -> Bool) {
        let end = ProcessInfo.processInfo.systemUptime + 4
        while !ready() {
            precondition(ProcessInfo.processInfo.systemUptime < end, "Private relay timed out")
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.015))
        }
    }

    private static func checkRelay(_ initial: VillageState, _ record: CognitionRecord) {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = SceneFile(support: directory)
        let app = "Stillwick.Tests." + UUID().uuidString, saver = app + ".reader"
        var town = initial, pulses = 0
        let owner = ScenePublisher(file: file, channel: app, eligible: { $0 == streets },
            take: { SceneEnvelope(ticket: $0, issued: $2, streets: $1, state: town) },
            advance: { _, _, stopping in
                guard !stopping else { return }
                pulses += 1
                if pulses == 2 { precondition(town.applyReflection(record)) }
            })
        defer { owner.close() }
        owner.invitation = { pulses == 2 ? invitation : nil }
        owner.reflection = { town.reflections.last }
        var projected: VillageState?, receipts = [CognitionRecord](), appointments = [Int]()
        let reader = SceneReader(file: file, channel: saver) { projected = $0?.state }
        reader.reflection = { receipt in
            precondition(projected?.applyReflection(receipt) == true)
            receipts.append(receipt)
        }
        reader.invitation = { appointments.append($0) }

        // Discard the owner's second confirmation, deliver a mismatched
        // ticket and then duplicate the requested repeat on the real ticket.
        var acks = [SceneSignal]()
        let sender = SceneSignals(channel: saver, listen: []) { _ in }
        let downstream = SceneSignals(channel: app, listen: [.ready, .ack, .performance, .revoke]) { signal in
            let payload = signal.reflection.flatMap(SceneReflection.init)
            if signal.kind == .ack {
                acks.append(signal)
                if acks.count == 2 {
                    sender.send(.ack, UUID(), number: signal.number, invitation: signal.invitation, reflection: payload)
                    return
                }
            }
            sender.send(signal.kind, signal.ticket, number: signal.number, invitation: signal.invitation,
                        reflection: payload, reading: signal.reading)
            if payload != nil {
                sender.send(.ack, signal.ticket, number: signal.number, invitation: signal.invitation, reflection: payload)
            }
        }
        let upstream = SceneSignals(channel: saver, listen: [.request, .pulse, .repeatAck, .finish, .abandon]) { signal in
            downstream.send(signal.kind, signal.ticket, signal.streets, number: signal.number)
        }
        defer { withExtendedLifetime(upstream) {} }

        reader.request(streets)
        wait { projected == initial }
        wait { reader.renew(); return acks.count == 2 }
        wait { reader.renew(); return !receipts.isEmpty }
        precondition(acks[1] == acks[2] && reader.reading == nil)
        wait { reader.renew(); return acks.count == 4 }
        precondition(pulses == 3 && receipts == [record] && appointments == [invitation])
        precondition(projected == town && acks.last?.reflection == nil)
        reader.finish()
        wait { !owner.busy }

        // The new envelope already includes the reflection. The model's
        // performance packet is optional and cannot create another receipt.
        projected = nil
        let sample = CognitionTelemetry(subject: "Zoë · Tomorrow’s plans", status: "Thinking", pending: 2,
                                        runs: 5, activePercent: 48, ageSeconds: 3)
        let current = AIReading(enabled: true, microseconds: nil, cognition: sample)
        owner.reading = { current }
        reader.request(streets)
        wait { projected == town && reader.reading == current }
        precondition(acks.last?.reflection == nil && receipts == [record])
        reader.finish()
        wait { !owner.busy }
        precondition(reader.reading == nil)
    }
}
