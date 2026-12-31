import AppKit

/// Review the real route, booked by two fixture decisions in a disposable
/// village. No poses, cast members or appointments are inserted directly.
@main @MainActor enum MeetingPreview {
    static let streets = District(StreetPanel.allCases)

    static func main() async throws {
        let args = CommandLine.arguments
        let bundle = Bundle(path: args[1])!
        if let file = ProcessInfo.processInfo.environment["STILLWICK_SOCIAL_PROOF"] {
            try await recorded(file, bundle, directory: args[2] == "--movie" ? nil : URL(fileURLWithPath: args[2]))
            return
        }
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        var shots = [StreetPanel: VillageState]()
        for step in 0..<(48*90) {
            if let meeting = state.familyScene.first, meeting.commitment, meeting.story == .tea,
               state.elapsed == meeting.start, shots[meeting.panel] == nil {
                precondition(state.valid)
                shots[meeting.panel] = state
                if shots.count == 3 { break }
            }
            if let issue = CognitionOpportunity.candidates(in: state).first {
                let row = issue.makeRecord(in: state, choice: 0, aim: .connect, model: "Qwen3 14B")!
                precondition(state.applyReflection(row), "Failed at step \(step)")
            }
            state.advance(NeighbourShift.midpoint, streets: streets)
        }
        precondition(shots.count == 3)
        for panel in StreetPanel.allCases {
            let movie = args[2] == "--movie"
            if movie && panel != .east { continue }
            try await render(shots[panel]!, panel, streets, bundle, name: panel.rawValue,
                             directory: movie ? nil : URL(fileURLWithPath: args[2]))
        }
    }

    /// A saved SocietyTrial decision can drive a second clip. Replay only
    /// the accepted agreement, with no new decisions and no change of cast.
    static func recorded(_ file: String, _ bundle: Bundle, directory: URL?) async throws {
        struct Proof: Decodable { let village: VillageState }
        let bytes = try Data(contentsOf: URL(fileURLWithPath: file))
        var state = try JSONDecoder().decode(Proof.self, from: bytes).village
        let lanes = District([.market, .east])
        guard state.valid, state.seed == 71, let promise = state.social.commitments.last(where: {
            $0.status == .accepted || $0.status == .deferred
        }) else { throw ReviewError.noAcceptedAgreement }
        let half = NeighbourShift.midpoint
        for _ in 0..<192 {
            if let scene = state.familyScene.first, scene.start == state.elapsed, scene.commitment,
               state.social.appointment(at: state.elapsed + half)?.id == promise.id {
                guard scene.people.map(\.id) == promise.cast else { throw ReviewError.noMeeting }
                if directory != nil { print("Recorded visit", scene.panel, promise.kind, state.date) }
                try await render(state, scene.panel, lanes, bundle, name: "Recorded", directory: directory)
                return
            }
            state.advance(half - state.elapsed % half, streets: lanes)
        }
        throw ReviewError.noMeeting
    }

    enum ReviewError: Error { case noAcceptedAgreement, noMeeting }

    static func render(_ start: VillageState, _ panel: StreetPanel, _ streets: District, _ bundle: Bundle,
                       name: String, directory: URL?) async throws {
        var first = start
        let scene = first.familyScene[0]
        let sites = NeighbourPlan(first).bookings.filter { $0.site.lane.panel == panel }
        let path = FamilyMarch(scene, day: first.lineage.day, avoiding: Set(sites.map(\.site)))
        let time = CommitmentGreeting(travel: path.travel)
        let one = path.tracks[0], two = path.tracks[1]
        let lead = path.cue(one, at: scene.start + time.arrival - 1)
        let guest = path.cue(two, at: scene.start + time.wave)
        let hello = path.cue(one, at: scene.start + time.wave)
        precondition(lead.clip == "walk" && guest.clip == "walk" && hello.clip == "wave" && hello.returning)
        precondition(lead.end - lead.start == path.travel && guest.end - guest.start == path.travel)
        precondition(lead.start >= scene.start && lead.end < guest.end)
        var resumed = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(first))
        resumed.advance(NeighbourShift.midpoint, streets: streets)
        precondition(resumed.valid && resumed.familyScene == [scene] &&
                     resumed.social.appointment(at: resumed.elapsed)?.status == .kept)
        let movie = directory == nil
        first.advance(movie ? 360 : (time.wave + 676)/2, streets: streets)
        let stop = path.lane.counter
        try await ReviewClip.draw(first, streets: streets, name: name, panel: panel,
            stop: stop, center: stop.x, count: 390, bundle: bundle,
            directory: directory)
    }
}
