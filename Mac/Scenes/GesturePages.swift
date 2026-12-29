import Foundation

/// Each clip has to fit before any layer adopts its remapped rectangles.
struct GesturePages<Key: GesturePage> {
    let book: SpriteBook
    let root: URL

    func load(_ page: Key) -> MotionAtlas.Sheet? {
        guard let sheet = MotionAtlas.read(root, name: page.rawValue, original: book.image, grid: book.sheet),
              page.clips.allSatisfy({ clip in
                  book.clips[clip]?.cells.allSatisfy { sheet.rects[$0] != nil } == true
              }) else { return nil }
        return sheet
    }
}
