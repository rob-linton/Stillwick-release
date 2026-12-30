extension PostOffice {
    /// Vary quiet hours between people. Every third morning still belongs
    /// to the regular work rota, and supper need never wait for the post.
    func ordinary(_ free: [Villager], line: Lineage, date: VillageDate) -> PostAssignment? {
        let h = date.hour, d = date.day
        guard (h == 6 && d % 3 != 1) || h == 18 || (h == 17 && d % 2 == 1) ||
              (h == 12 && d.isMultiple(of: 4)) else { return nil }
        let grown = free.filter { $0.stage(on: line.day).grown }
        let young = free.filter { !$0.stage(on: line.day).grown }
        guard !grown.isEmpty else { return nil }
        let slot = (d * 5 + h) % grown.count
        var action: PostAction = [.sweep,.garden,.book,.feed,.shop,.play,.together][(d + h) % 7]
        if h == 6 { action = d % 2 == 0 ? .sweep : .garden }
        if action == .together {
            let pairs = grown.compactMap { a -> [Int]? in
                guard let b = a.partner, b > a.id, grown.contains(where: { $0.id == b }) else { return nil }
                return [a.id,b]
            }
            if let pair = pairs.first(where: { line.person($0[0])?.stage(on: line.day) == .elder }) ?? pairs.first {
                return PostAssignment(.together, pair)
            }
            action = .book
        }
        if action == .play {
            if !young.isEmpty { return PostAssignment(.play, [young[d % young.count].id]) }
            action = .feed
        }
        return PostAssignment(action, [grown[slot].id])
    }
}
