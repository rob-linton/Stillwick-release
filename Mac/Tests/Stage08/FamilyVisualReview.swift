import AppKit

extension FamilyVisual {
    static let reel = [("child", 528, 216), ("baking", 652, 180), ("adolescent", 612, 201),
                       ("wedding", 420, 414), ("birth", 510, 240), ("newBaker", 580, 237),
                       ("oven", 540, 321), ("funeral", 510, 282)]

    /// Real painted backgrounds for the reel. Crop only the camera, never
    /// the coordinates used to walk or to test foreground occlusion.
    static func render(_ start: VillageState, name: String, bundle: Bundle, directory: URL?,
                       at first: Int = 342, count: Int = 558) async throws {
        let panel: StreetPanel, stop: Pavement, center: CGFloat, offset: Int
        if name == "oven" {
            let baker = oven(in: start)!
            panel = baker.site.lane.panel
            stop = baker.target
            center = stop.x - 0.19 * stop.height * baker.site.lane.approach
            offset = 900
        } else {
            let group = march(in: start)
            panel = group.scene.panel
            stop = group.lane.counter
            let marks = group.tracks.map { $0.stop.x }
            center = marks.count == 5 ? (marks.min()! + marks.max()!) / 2 : stop.x
            offset = group.scene.occasion == .work ? 726 : 900
        }
        var state = start
        let movie = directory == nil
        state.advance(movie ? first : offset, streets: streets)
        try await ReviewClip.draw(state, streets: streets, name: name, panel: panel, stop: stop,
                                  center: center, count: count, bundle: bundle, directory: directory)
    }
}
