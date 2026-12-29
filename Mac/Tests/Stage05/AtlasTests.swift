import AppKit

/// Every possible hold must match the PNG, including transparent edges.
/// The reference indexes rows from the top, independently of CALayer.
@MainActor
enum AtlasTests {
    static func compare(_ cast: CastArt) {
        let art = cast.art, route = art.route
        var count = 0
        func verify(_ name: String, _ atlas: CGImage, _ sheet: Delivery.Sheet, _ indices: Set<Int>) {
            autoreleasepool {
                let reference = CGContext(data: nil, width: atlas.width, height: atlas.height,
                                          bitsPerComponent: 8, bytesPerRow: 0, space: atlas.colorSpace!,
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                reference.draw(atlas, in: CGRect(x: 0, y: 0, width: atlas.width, height: atlas.height))
                let width = atlas.width / sheet.columns, height = atlas.height / sheet.rows
                let stride = reference.bytesPerRow
                precondition(cast.restingCell(atlas, rect: .zero) == nil)
                for index in indices {
                    let rect = sheet.rect(index)
                    guard let cell = cast.restingCell(atlas, rect: rect),
                          cell.width == width, cell.height == height,
                          cell.alphaInfo == .premultipliedLast, cell.bitsPerPixel == 32,
                          let bytes = cell.dataProvider?.data, let pixels = CFDataGetBytePtr(bytes)
                    else { fatalError("Missing or invalid \(name) hold \(index)") }
                    let offset = (index / sheet.columns) * height * stride + (index % sheet.columns) * width * 4
                    withExtendedLifetime(bytes) {
                        for row in 0..<height {
                            let expected = reference.data!.advanced(by: offset + row * stride)
                            let actual = pixels.advanced(by: row * cell.bytesPerRow)
                            precondition(memcmp(expected, actual, width * 4) == 0, "Changed \(name) cell \(index)")
                        }
                    }
                    count += 1
                }
            }
        }
        verify("Apprentice", art.atlas, route.body, Set(route.frames.map { $0.torso.rest }))
        verify("Steps", art.steps, route.legs, Set(route.frames.map { $0.near.rest } + route.frames.map { $0.far.rest }))
        verify("Head", art.head, route.heads, Set(route.frames.map { $0.head.rest }))
        verify("Hair", art.hair, route.hair, Set(route.frames.map { $0.hair.rest }))
        for book in [cast.smith, cast.cat] {
            verify("Gesture", book.image, book.sheet, Set(0..<(book.sheet.columns * book.sheet.rows)))
        }
        print(count, "resting cells matched their original RGBA rows on all six sheets")
    }
}
