import Foundation

/// Each clip has to fit before any layer adopts its remapped rectangles.
struct SmithPages {
    let smith: SpriteBook
    let root: URL

    func load(_ page: SmithPage) -> MotionAtlas.Sheet? {
        guard let sheet = MotionAtlas.read(root, name: page.rawValue, original: smith.image, grid: smith.sheet),
              page.clips.allSatisfy({ clip in
                  smith.clips[clip]?.cells.allSatisfy { sheet.rects[$0] != nil } == true
              }) else { return nil }
        return sheet
    }
}
