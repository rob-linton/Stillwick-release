/// One small record per pair, even when they meet at several stalls.
/// Each remembers the other independently. A favour matters more to the
/// recipient. A second visit that same day cannot earn another greeting.
struct Friendships: Codable, Equatable {
    private struct Tie: Codable, Equatable {
        let first, second: Neighbour
        var days = 0, last = 0
        var fromFirst = 0, fromSecond = 0

        func matches(_ a: Neighbour, _ b: Neighbour) -> Bool {
            (first == a && second == b) || (first == b && second == a)
        }
    }

    private var ties: [Tie] = []

    mutating func vacate(_ former: Set<Neighbour>) {
        ties.removeAll { former.contains($0.first) || former.contains($0.second) }
    }

    func affection(_ a: Neighbour, for b: Neighbour) -> Int {
        guard let tie = ties.first(where: { $0.matches(a, b) }) else { return 0 }
        return tie.first == a ? tie.fromFirst : tie.fromSecond
    }

    func friendly(_ a: Neighbour, _ b: Neighbour) -> Bool {
        if a.home == b.home { return true }
        guard let tie = ties.first(where: { $0.matches(a, b) }) else { return false }
        return tie.days >= 2 && min(tie.fromFirst, tie.fromSecond) >= 2
    }

    mutating func meet(_ a: Neighbour, _ b: Neighbour, day: Int, helped: Neighbour?) {
        let i = ties.firstIndex(where: { $0.matches(a, b) }) ?? ties.count
        if i == ties.count {
            ties.append(Tie(first: a, second: b))
        }
        guard ties[i].last < day else { return }
        var tie = ties[i]
        tie.last = day
        tie.days += 1
        tie.fromFirst = min(12, tie.fromFirst + (helped == tie.first ? 2 : 1))
        tie.fromSecond = min(12, tie.fromSecond + (helped == tie.second ? 2 : 1))
        ties[i] = tie
    }

    /// A standing invitation carries weight, but today's business calls
    /// favour a different face for tea.
    func chooseGuest(for host: Neighbour, among guests: [Neighbour], day: Int, draw: inout VillageRandom) -> Neighbour {
        var best = guests[0], score = Int.min
        for guest in guests {
            let met = ties.contains { $0.matches(host, guest) && $0.last == day }
            let value = min(4, affection(host, for: guest)) + draw.choose(6) - (met ? 8 : 0)
            if value > score {
                best = guest
                score = value
            }
        }
        return best
    }

    mutating func fade(day: Int) {
        guard day.isMultiple(of: 90) else { return }
        for i in ties.indices where day - ties[i].last >= 90 {
            ties[i].fromFirst = max(0, ties[i].fromFirst - 1)
            ties[i].fromSecond = max(0, ties[i].fromSecond - 1)
        }
    }

    func valid(day: Int) -> Bool {
        let n = Neighbour.allCases.count
        guard ties.count <= n * (n - 1) / 2 else { return false }
        for (i, tie) in ties.enumerated() {
            guard tie.first != tie.second, tie.days > 0, tie.days <= tie.last, tie.last <= day,
                  (0...12).contains(tie.fromFirst), (0...12).contains(tie.fromSecond),
                  !ties.prefix(i).contains(where: { $0.matches(tie.first, tie.second) })
            else { return false }
        }
        return true
    }
}
