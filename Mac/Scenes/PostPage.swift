/// Each outing needs one book per person. Keep correspondence separate from
/// the ordinary afternoon jobs, with the same walking and turn drawings.
enum PostPage {
    static func outfit(_ page: FamilyPage, _ action: PostAction, _ index: Int) -> FamilyPage {
        if action == .visit || (action == .together && index == 0) { return page.offDuty }
        let costume: String
        switch page {
        case let .road(neighbour): costume = neighbour.rawValue
        case let .outfit(key): costume = key
        }
        let mail = [.write, .reply, .post, .read, .sort, .book].contains(action)
        return .outfit((mail ? "post-mail-" : "post-life-") + costume)
    }

    static func clips(_ name: String) -> Set<String> {
        let road: Set<String> = ["stand", "walk", "turn"]
        let young = ["child", "girl", "youth", "maiden"].contains { name.hasSuffix("-" + $0) }
        if name.hasPrefix("Family-post-mail-") {
            let paper = road.union(["write", "post", "read"])
            return young ? paper : paper.union(["book", "sort"])
        }
        if young { return road.union(["play", "look"]) }
        return road.union(["feed", "garden", "sweep", "shop", "look", "linked", "unlink", "wave", "bow"])
    }
}
