import Foundation

/// Exercise the autonomous population rules independently of the renderer,
/// market clock and optional local choices. The owner tests cover SQLite.
final class LineageTrials {
    private var totals: [LifeKind:Int] = [:]
    private var minimum = 24, maximum = 0, crossings = 0, vacancies = 0
    private var bytes: [Int:Int] = [:]
    private var firstLessons = 0, handovers = 0, largest = 0, archiveBytes = 0
    private let encoder = JSONEncoder()

    func run() throws {
        for seed in 1...100 { try trial(seed) }
        precondition(vacancies == 0 && firstLessons == 100 && handovers == 100)
        precondition(LifeKind.allCases.allSatisfy { totals[$0, default: 0] > 0 })
        print("100 seeds × 200 years, \(crossings) milestones, population \(minimum)…\(maximum)")
        print(LifeKind.allCases.map { "\($0.rawValue) \(totals[$0,default: 0])" }.joined(separator: ", "))
        print("Zero open trade-years, kin violations, unattended minors, negative keepsakes or duplicate effects")
        print("Annual live JSON peak \(largest) bytes, largest 200-year event array \(archiveBytes) bytes")
        print("Live JSON means " + bytes.keys.sorted().map { "year \($0) \(bytes[$0]! / 100) bytes" }.joined(separator: ", "))
    }

    private func trial(_ seed: Int) throws {
        var village = Lineage(seed: UInt64(seed))
        var archive = [LifeEvent]()
        var births = Set(village.people.map(\.id))
        var deceased = Set<Int>()
        var inherited = Set<Int>()
        var funerals = Set<Int>()
        var weddings = Set<Int>()
        var arrivals = Set<Int>()
        var replacements = Set<Int>()
        precondition(village.valid)
        bytes[0, default: 0] += try encoder.encode(village).count
        while village.day < 200*360 {
            let previous = village
            let next = village.nextMilestone
            precondition((1...90).contains(next-previous.day))
            village.advance(to: next)
            precondition(village.valid, "seed \(seed), day \(next)")
            crossings += 1
            minimum = min(minimum, village.people.count)
            maximum = max(maximum, village.people.count)
            vacancies += LifeTrade.allCases.filter { $0.isWork && village.holder($0) == nil }.count
            for resident in village.people {
                if let id = resident.partner {
                    let spouse = village.person(id)!
                    precondition(spouse.partner == resident.id && !spouse.related(to: resident))
                    precondition(resident.stage(on: next).grown && spouse.stage(on: next).grown)
                }
                if !resident.stage(on: next).grown {
                    let carer = village.person(resident.guardian!)!
                    precondition(carer.stage(on: next).grown && carer.home == resident.home)
                    precondition(resident.trade?.isWork != true)
                }
                precondition(resident.keepsakes >= 1)
            }
            for event in village.events {
                precondition(event.id == archive.count+1 && event.day == next)
                totals[event.kind,default: 0] += 1
                let source = event.cause.map { archive[$0-1] }
                let subject = event.subject
                switch event.kind {
                case .birth, .adoption:
                    if let source {
                        precondition(source.kind == .wedding && arrivals.insert(source.id).inserted)
                    }
                    let child = village.person(subject)!
                    precondition(child.guardian == event.other && child.parents.first == event.other)
                    precondition(child.accent == village.person(event.other!)?.accent)
                    precondition(births.insert(subject).inserted)
                case .arrival:
                    precondition(births.insert(subject).inserted)
                case .departure:
                    precondition(village.person(subject) == nil && event.amount > 0)
                case .wedding:
                    precondition(source?.kind == .courtship && weddings.insert(source!.id).inserted)
                    precondition(previous.person(subject)?.partner == nil && previous.person(event.other!)?.partner == nil)
                    precondition(event.witnesses.count == 2 && village.person(subject)?.partner == event.other)
                case .courtship:
                    let tie = village.bond(subject, event.other!)!
                    precondition(tie.dates >= 3 && min(tie.likedByA,tie.likedByB) >= 12)
                case .death:
                    precondition(deceased.insert(subject).inserted && village.person(subject) == nil)
                    precondition(previous.person(subject)?.lastDay == next)
                case .inheritance:
                    precondition(source?.kind == .death && source?.subject == subject && inherited.insert(subject).inserted)
                    let heir = event.other!
                    precondition(previous.person(subject)?.keepsakes == event.amount)
                    precondition(village.person(heir)?.keepsakes == previous.person(heir)!.keepsakes + event.amount)
                case .funeral:
                    precondition(source?.kind == .death && source?.subject == subject && funerals.insert(subject).inserted)
                    precondition(source!.day+1 == next && previous.mourning.first?.heir == event.other)
                case .succession:
                    precondition(source?.kind == .retirement || source?.kind == .death)
                    precondition(replacements.insert(source!.id).inserted && event.other == source?.subject)
                    precondition(village.holder(event.trade!)?.id == subject)
                    if source?.kind == .retirement { precondition(event.amount >= Lineage.training) }
                    if subject == 7 && event.trade == .baker {
                        precondition(next == 12*360 && event.other == 2)
                        handovers += 1
                    }
                case .lesson:
                    if subject == 7 && event.amount == 1 {
                        precondition(next == 1 && event.trade == .baker && event.other == 2)
                        firstLessons += 1
                    }
                case .retirement:
                    precondition(previous.person(subject)!.age(on: next) >= 65)
                }
                archive.append(event)
            }
            precondition(deceased == inherited)
            precondition(deceased.subtracting(funerals) == Set(village.mourning.map { $0.deceased.id }))
            if next.isMultiple(of: 360) {
                let size = try encoder.encode(village).count
                largest = max(largest, size)
                if next == 360 || next.isMultiple(of: 18_000) { bytes[next/360, default: 0] += size }
            }
        }
        archiveBytes = max(archiveBytes, try encoder.encode(archive).count)
        precondition(village.nextID == births.count && village.lastEvent == archive.count)
    }
}
