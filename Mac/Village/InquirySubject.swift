/// All counts cover two complete watched dates. Smaller is preferable.
enum InquirySubject: String, Codable, CaseIterable {
    case access, funding, food, fairness, workforce, reliability, distribution

    var title: String {
        switch self {
        case .access: return "Site closures"
        case .funding: return "Repeat contributions"
        case .food: return "Meal shortages"
        case .fairness: return "Household inequality"
        case .workforce: return "Unfinished work"
        case .reliability: return "Missed targets"
        case .distribution: return "Uneven street investment"
        }
    }

    var unit: String {
        switch self {
        case .access: return "closed site half-hours"
        case .funding: return "repeat payments"
        case .food: return "meal shortfalls"
        case .fairness: return "coins of maximum closing wealth gap"
        case .workforce: return "failed proposals"
        case .reliability: return "missed trial targets"
        case .distribution: return "orders on one street alone"
        }
    }

    var remedy: CouncilPolicy {
        switch self {
        case .access: return .emergency
        case .funding: return .fairness
        case .food: return .winter
        case .fairness: return .thrift
        case .workforce: return .reserve
        case .reliability: return .maintenance
        case .distribution: return .rotation
        }
    }

    var threshold: Int {
        switch self {
        case .access: return 24
        case .fairness: return 24
        case .distribution: return 2
        default: return 1
        }
    }

    func count(in council: VillageCouncil) -> Int {
        let days = council.history.suffix(2)
        func total(_ field: KeyPath<CouncilDay, Int>) -> Int { days.reduce(0) { $0 + $1[keyPath: field] } }
        switch self {
        case .access: return total(\.closedHalfHours)
        case .funding: return total(\.repeatPayers)
        case .food: return total(\.shortages)
        case .fairness: return days.map(\.wealthGap).max() ?? 0
        case .workforce: return total(\.failures)
        case .reliability:
            return council.reviews.filter { review in
                !review.success && review.term.reviewDay == VillageDate(ticks: review.tick).day &&
                    days.contains { $0.day == VillageDate(ticks: review.tick).day }
            }.count
        case .distribution:
            let totals = (0..<3).map { i in days.reduce(0) { $0 + $1.ordersByStreet[i] } }
            return totals.filter { $0 > 0 }.count == 1 ? total(\.orders) : 0
        }
    }
}

extension CouncilPolicy {
    var subject: InquirySubject {
        switch self {
        case .maintenance: return .reliability
        case .emergency, .teaching, .festival: return .access
        case .fairness: return .funding
        case .winter: return .food
        case .thrift: return .fairness
        case .reserve: return .workforce
        case .rotation: return .distribution
        }
    }
}
