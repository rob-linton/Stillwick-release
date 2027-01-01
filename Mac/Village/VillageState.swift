import Foundation

/// Every time is expressed in admitted ticks. A new session always
/// establishes a fresh monotonic origin, even after a crash or reboot.
struct VillageState: Codable, Equatable {
    static let currentSchema = 17
    static let byteLimit = 512 * 1024
    static let firstFamilySchema = 4
    let schema: Int
    // A saved pre-upgrade booking can finish before the first trade hour.
    // Once trading begins, a missing ledger must never mint fresh supplies.
    private let tradeOpening: Int
    let village: UUID
    let seed: UInt64
    private(set) var elapsed = 0
    private(set) var round = 0
    private(set) var phase = 0
    private(set) var job: Errand
    private(set) var goods = Inventory()
    private(set) var neighbourhood: Neighbourhood
    private(set) var life: VillageLife
    private(set) var homes: HouseholdEconomy
    private(set) var post = PostOffice()
    private(set) var places = VillagePlaces()
    private(set) var bulletins = [Bulletin]()
    private(set) var stories: VillageStories
    private(set) var minds = VillageMinds()
    private(set) var outlook = SocialOutlook()
    private(set) var thoughts = [ThoughtRecord]()
    private(set) var reflections = [CognitionRecord]()
    private(set) var social = SocialLedger()
    private(set) var collective = CollectiveLedger()
    private(set) var council = VillageCouncil()
    var date: VillageDate { VillageDate(ticks: elapsed) }
    var schedule: Schedule { Schedule(job) }

    init(seed: UInt64, streets: District, id: UUID = UUID()) {
        schema = Self.currentSchema
        tradeOpening = 0
        village = id
        self.seed = seed
        job = Errand(number: 0, previous: .market, available: streets, seed: seed)
        neighbourhood = Neighbourhood(seed: seed, streets: streets)
        life = VillageLife(seed: seed, starting: 1)
        homes = HouseholdEconomy(lineage: life.lineage, tick: 0, marketMeals: neighbourhood.market.homes.meals)
        stories = VillageStories()
        minds = VillageMinds(lineage: life.lineage, seed: seed)
        life.plan(neighbourhood, at: date)
        neighbourhood.planTrade(life)
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        let version = try values.decode(Int.self, forKey: .schema)
        schema = Self.currentSchema
        village = try values.decode(UUID.self, forKey: .village)
        seed = try values.decode(UInt64.self, forKey: .seed)
        elapsed = try values.decode(Int.self, forKey: .elapsed)
        round = try values.decode(Int.self, forKey: .round)
        phase = try values.decode(Int.self, forKey: .phase)
        job = try values.decode(Errand.self, forKey: .job)
        goods = try values.decode(Inventory.self, forKey: .goods)
        switch version {
        case 1 where !values.contains(.neighbourhood):
            let streets = District([.market, job.visit.panel, job.smith.panel])
            neighbourhood = Neighbourhood(seed: seed, streets: streets, ticks: elapsed, inventory: goods, legacy: true)
        case 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, Self.currentSchema:
            neighbourhood = try values.decode(Neighbourhood.self, forKey: .neighbourhood)
            if version == 2, !neighbourhood.migrateHistory() {
                throw DecodingError.dataCorruptedError(forKey: .schema, in: values,
                    debugDescription: "Version 2 cannot contain personal history")
            }
        default:
            throw DecodingError.dataCorruptedError(forKey: .schema, in: values, debugDescription: "Invalid village version")
        }
        if version >= 5 {
            tradeOpening = try values.decode(Int.self, forKey: .tradeOpening)
        } else {
            tradeOpening = neighbourhood.trade == nil ? elapsed / NeighbourShift.duration + 1 : 0
        }
        if version >= Self.firstFamilySchema {
            life = try values.decode(VillageLife.self, forKey: .life)
        } else {
            guard !values.contains(.life) else {
                throw DecodingError.dataCorruptedError(forKey: .life, in: values, debugDescription: "Unexpected family history")
            }
            // Start ageing here. Never invent years, deaths or meetings for an old village.
            life = VillageLife(seed: seed, starting: VillageDate(ticks: elapsed).day)
        }
        if version == 12 { social = try values.decode(Society12.self, forKey: .social).ledger }
        if version >= 13 { social = try values.decode(SocialLedger.self, forKey: .social) }
        if version >= 14 { collective = try values.decode(CollectiveLedger.self, forKey: .collective) }
        if version >= 15 {
            council = try values.decode(VillageCouncil.self, forKey: .council)
            if version == 15 && council.mode == .governance || version == 16 && council.mode == .compromise {
                council.mode = .research
            }
        }
        if version >= 11 { reflections = try values.decode([CognitionRecord].self, forKey: .reflections) }
        if version >= 10 { thoughts = try values.decode([ThoughtRecord].self, forKey: .thoughts) }
        if version >= 9 {
            minds = try values.decode(VillageMinds.self, forKey: .minds)
            outlook = try values.decode(SocialOutlook.self, forKey: .outlook)
        } else {
            // Old saves establish traits from permanent identities. No
            // private experiences or prior predictions are inferred.
            guard life.lineage.valid else {
                throw DecodingError.dataCorruptedError(forKey: .life, in: values, debugDescription: "Invalid resident register")
            }
            minds = VillageMinds(lineage: life.lineage, seed: seed)
        }
        if version >= 8 {
            places = try values.decode(VillagePlaces.self, forKey: .places)
            bulletins = try values.decode([Bulletin].self, forKey: .bulletins)
        }
        if version >= 7 { post = try values.decode(PostOffice.self, forKey: .post) }
        else if (0...1_000_000_000_000).contains(elapsed), VillageDate(ticks: elapsed).hour == 18,
                neighbourhood.leave == nil, life.leave(at: 18, continuing: true) != nil {
            // Permit an older 18:00 roster to finish on its own terms.
            post.priorShift = elapsed / NeighbourShift.duration
        }
        if version >= 6 {
            homes = try values.decode(HouseholdEconomy.self, forKey: .homes)
            stories = try values.decode(VillageStories.self, forKey: .stories)
        } else {
            guard (0...1_000_000_000_000).contains(elapsed), life.lineage.valid else {
                throw DecodingError.dataCorruptedError(forKey: .life, in: values, debugDescription: "Invalid household register")
            }
            homes = HouseholdEconomy(lineage: life.lineage, tick: elapsed, marketMeals: neighbourhood.market.homes.meals)
            stories = VillageStories()
        }
    }

    var valid: Bool {
        let hour = elapsed / NeighbourShift.duration
        guard schema == Self.currentSchema, tradeOpening >= 0, tradeOpening <= hour + 1,
              (neighbourhood.trade != nil) == (hour >= tradeOpening),
              job.valid, goods.balanced, (0...100_000_000).contains(round),
              (0...1_000_000_000_000).contains(elapsed), elapsed >= phase,
              phase >= 0, WorkshopHours.valid(job.overnight, from: elapsed - phase),
              neighbourhood.revision == elapsed / NeighbourShift.midpoint,
              life.valid(neighbourhood, at: date, priorShift: post.priorShift == hour),
              neighbourhood.valid(seed: seed, inventory: goods, tick: elapsed, familyDay: lineage.day),
              homes.valid(lineage: lineage, tick: elapsed, marketMeals: neighbourhood.market.homes.meals),
              minds.valid(lineage: life.lineage, tick: elapsed, seed: seed),
              council.research?.valid(in: self) != false,
              council.outlook?.valid(in: self) != false,
              outlook.valid(in: self), social.valid(in: self), validReflections,
              thoughts.count <= ThoughtRecord.limit, thoughts.allSatisfy({ $0.valid(in: self) }),
              zip(thoughts, thoughts.dropFirst()).allSatisfy({ $0.tick < $1.tick }),
              stories.valid(in: self), post.valid(self), places.valid(self), collective.valid(in: self), council.valid(in: self),
              Bulletin.valid(bulletins, through: elapsed, day: lineage.day), neighbourhood.trade?.valid(in: self) != false else { return false }
        let plan = schedule
        return (0..<plan.end).contains(phase)
            && goods.stool == ((plan.offer..<plan.take).contains(phase) ? 4 : 0)
            && goods.basket == ((plan.offer..<plan.refill).contains(phase) ? 0 : 4)
            && goods.forge == (round + (phase >= plan.take ? 1 : 0)) * 4
    }

    private var validReflections: Bool {
        guard CognitionRecord.validHistory(in: self) else { return false }
        // A current half-hour can still be checked against the exact menu.
        guard let last = reflections.last,
              last.tick / NeighbourShift.midpoint == neighbourhood.revision else { return true }
        var previous = self
        previous.reflections.removeLast()
        if last.kind == .council { return council.matches(last) }
        if last.kind == .civic { return collective.matches(last) }
        if last.kind == .negotiation || last.kind == .initiative || last.kind == .response {
            return social.matches(last, in: self)
        }
        if last.kind == .exchange && previous.social.commitments.last?.id == last.tick {
            previous.social.commitments.removeLast()
        }
        // This very answer can change tomorrow's motive. Replaying a new
        // initiative here would rank it against the menu it just replaced.
        // Older receipts predate proposals and can still use Stage 17 rules.
        if let mind = previous.minds.mind(last.actor), let person = lineage.person(last.actor),
           let issue = CognitionIssue.next(for: mind, in: previous, proactive: false),
           issue.kind == last.kind, issue.evidence == last.evidence, issue.partner == last.partner,
           issue.choices(for: person, day: lineage.day).contains(last.stance) { return true }
        return last.admissible(in: previous, initiative: false)
    }

    /// Normal owner and projection updates carry the exact same receipt.
    /// A projection can have stepped just past a half-hour boundary.
    @discardableResult
    mutating func applyReflection(_ record: CognitionRecord) -> Bool {
        apply(record, initiative: true)
    }

    /// Controlled Stage 17 replay on a disposable village.
    @discardableResult
    mutating func applyBaselineReflection(_ record: CognitionRecord) -> Bool {
        apply(record, initiative: false)
    }

    private mutating func apply(_ record: CognitionRecord, initiative: Bool) -> Bool {
        guard record.valid(in: self), CognitionRecord.available(record.tick / NeighbourShift.midpoint,
              in: self, at: record.tick, actor: record.actor),
              elapsed - record.tick <= 2 * VillageClock.rate,
              record.admissible(in: self, initiative: initiative) else { return false }
        if record.kind == .council {
            guard initiative, let choice = record.stance.councilChoice,
                  let issue = council.issue(for: record.actor, in: self),
                  let person = lineage.person(record.actor) else { return false }
            let point = record.argument?.statement(in: council, stance: record.stance)
            council.record(choice, for: person, issue: issue, at: record.tick, source: record.model,
                           argument: point, evidence: record.policyEvidence)
            guard council.lastTurn == record.tick else { return false }
        } else if record.kind == .civic {
            guard initiative, let choice = record.stance.collectiveChoice, let id = record.agreement,
                  applyCollective(choice, id: id, actor: record.actor, at: record.tick, source: record.model)
            else { return false }
        } else if initiative {
            let snapshot = self
            social.record(record, in: snapshot)
        }
        if reflections.count == CognitionRecord.limit { reflections.removeFirst() }
        reflections.append(record)
        return true
    }

    mutating func remember(_ thought: ThoughtRecord) {
        guard thought.valid(in: self), thought.tick > (thoughts.last?.tick ?? 0) else { return }
        if thoughts.count == ThoughtRecord.limit { thoughts.removeFirst() }
        thoughts.append(thought)
    }

    mutating func record(_ forecast: OutlookRequest, mask: Int) {
        outlook.accept(forecast, mask: mask)
    }

    mutating func record(_ choice: PlaceChoice) { places.pending = choice }
    mutating func record(_ choice: GoalChoice) { post.pending = choice }
    mutating func record(_ choice: StoryChoice) { stories.pending = choice }
    mutating func record(_ choice: Invitation) { neighbourhood.accept(choice) }
    mutating func record(_ choice: HelpChoice) { neighbourhood.accept(choice) }

    mutating func redirect(_ streets: District) {
        job.redirect(streets, phase: phase)
        if elapsed == 0 {
            neighbourhood.initialDistrict(streets)
            life.plan(neighbourhood, at: date)
            neighbourhood.planTrade(life)
        }
    }

    mutating func setPace(_ pace: VillagePace) { life.pace = pace }

    @discardableResult
    mutating func applyCollective(_ choice: CollectiveChoice, id: Int, actor: Int, at tick: Int, source: String) -> Bool {
        guard tick <= elapsed, tick / NeighbourShift.midpoint == neighbourhood.revision,
              let issue = collective.issue(for: actor, in: self), issue.id == id,
              issue.admissible(at: tick), issue.choices.contains(choice), let speaker = lineage.person(actor) else { return false }
        collective.record(choice, for: speaker, issue: issue, at: tick, source: source)
        return true
    }

    private mutating func advanceTown(through tick: Int, streets: District, projecting: Bool) {
        while neighbourhood.revision < tick / NeighbourShift.midpoint {
            let revision = neighbourhood.revision + 1
            let time = revision * NeighbourShift.midpoint
            let date = VillageDate(ticks: time)
            // Compare the last fully settled slot before this boundary can
            // change household balances, street assignments or membership.
            if !projecting, council.mode.usesHistory, council.outlook != nil {
                let settled = self
                council.outlook?.followForecasts(time, in: settled)
            }
            if revision.isMultiple(of: 2), date.hour == 0 {
                life.midnight(in: &neighbourhood)
            }
            let smithPresent = onDuty(.smith, at: time) != nil
            neighbourhood.advance(through: time, seed: seed, streets: streets,
                                  leave: life.leave(at: date.hour), smithPresent: smithPresent, familyDay: lineage.day)
            homes.advance(lineage: life.lineage, street: neighbourhood, tick: time, smithPresent: smithPresent)
            let beforeCouncil = self
            council.advance(time, in: beforeCouncil)
            if revision.isMultiple(of: 2) {
                life.plan(neighbourhood, at: date)
                stories.open(at: time, life: &life, town: neighbourhood, homes: homes)
                post.open(time, life: &life, town: neighbourhood, homes: homes, stories: stories)
                var contest: AlternativeTrial?
                collective.open(time, life: life, town: neighbourhood, places: &places,
                                homes: &homes, post: post, council: council,
                                archive: { contest = $0 })
                if let contest { council.research?.keep(contest) }
                places.open(time, life: &life, town: neighbourhood, homes: &homes, post: &post,
                            stories: stories, collective: collective)
                social.open(time, life: &life, town: neighbourhood, homes: homes,
                            stories: &stories, post: &post, places: places)
                collective.gather(time, life: &life, town: neighbourhood, post: &post,
                                  stories: stories, places: places, council: council)
                council.scheduleAssembly(time, life: &life, town: neighbourhood, post: &post,
                                         stories: stories, places: places, collective: collective)
                neighbourhood.planTrade(life)
            } else {
                stories.complete(at: time, homes: &homes)
                social.settle(time, life: life, stories: stories)
                post.settle(time, life: &life, homes: &homes, street: &neighbourhood)
                places.settle(time, life: life, post: post)
                collective.settle(time, life: life, places: places, social: &social)
                if collective.enabled {
                    let snapshot = self
                    collective.localTurn(at: time, in: snapshot)
                }
                let beforeTurn = self
                council.localTurn(at: time, in: beforeTurn)
                life.meet(neighbourhood.bookings, smithPresent: smithPresent, story: stories.current?.kind)
            }
            // Forecasts need the consequences of actions, but must never
            // learn from an imagined event or issue an imaginary bulletin.
            if projecting { continue }
            if council.mode.usesResearch {
                let facts = self
                council.studyOutcomes(at: time, in: facts)
            }
            minds.advance(at: time, life: life, town: neighbourhood, homes: homes,
                          stories: stories, post: post, places: places, seed: seed)
            social.observe(minds, homes: homes, at: time)
            if social.adaptive {
                let snapshot = self
                social.learnOutcomes(in: snapshot, at: time)
            }
            outlook.settle(date, lineage: life.lineage)
            if let entry = Bulletin.report(time, life: life, town: neighbourhood, post: post, places: places, stories: stories) {
                if bulletins.count == Bulletin.limit { bulletins.removeFirst() }
                bulletins.append(entry)
            }
        }
    }

    /// Work is proportional to decisions crossed, independent of frame rate.
    /// The caller commits both the new state and any receipts together.
    @discardableResult
    mutating func advance(_ ticks: Int, streets: District, projecting: Bool = false) -> [Receipt] {
        var left = ticks
        var events = [Receipt]()
        while left > 0 {
            let plan = schedule
            let next = min(plan.end, phase + left)
            func passed(_ time: Int) -> Bool { phase < time && time <= next }
            for (time, event) in [(plan.offer, BreadEvent.offered), (plan.take, .received), (plan.refill, .packed)] {
                if passed(time) {
                    let tick = elapsed - phase + time
                    advanceTown(through: tick, streets: streets, projecting: projecting)
                    // A standing order can be left at the counter. Only two
                    // present workers can remember a personal handover.
                    let met = event == .received && onDuty(.apprentice, at: tick) != nil && onDuty(.smith, at: tick) != nil
                    if met { life.meet(.apprentice, .smith, help: true) }
                    neighbourhood.workshop(event, at: tick, inventory: &goods, witnessed: met)
                    events.append(Receipt(round: round, event: event, tick: tick))
                }
            }
            left -= next - phase
            elapsed += next - phase
            phase = next
            if phase == plan.end {
                // Settle appointments against the departing shift's opening
                // tick, even if a single replay step crossed the entire round.
                advanceTown(through: elapsed, streets: streets, projecting: projecting)
                round += 1
                phase = 0
                let habits = WorkshopHabits(neighbourhood.society.memories, date: date, seed: job.seed)
                job = Errand(number: round, previous: job.visit, available: streets, seed: job.seed,
                             habits: habits, overnight: WorkshopHours.atHome(from: elapsed, season: season))
            }
        }
        advanceTown(through: elapsed, streets: streets, projecting: projecting)
        return events
    }
}

extension VillageState {
    /// Only used to compare disposable villages with the original policy.
    mutating func useStage18Policy() { social.adaptive = false; useStage19Policy() }
    mutating func useStage19Policy() { collective = CollectiveLedger(enabled: false); useStage20Policy() }
    mutating func useStage20Policy() { council = VillageCouncil(mode: .off) }

    mutating func useStage22Policy() { council = VillageCouncil(mode: .compromise) }
    mutating func useStage21Policy() { council = VillageCouncil(mode: .governance) }

    /// Simulate on a value copy. Never expose a mutable live policy to the model.
    func scenario(_ option: CouncilPolicy?, condition: CouncilCondition? = nil) -> VillageState {
        var result = self
        result.council.simulate(option, condition: condition)
        return result
    }
}

#if STILLWICK_RESEARCH
extension VillageState {
    mutating func studyCouncil(_ mode: CouncilMode) { council = VillageCouncil(mode: mode) }
    mutating func studyPublicMemory() { council = VillageCouncil(mode: .memory) }
    mutating func studyShortage() { homes.studyShortage() }
}
#endif
