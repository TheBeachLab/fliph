import AppKit
import CoreImage
import XCTest
@testable import FlipCore

final class PointerImageTests: XCTestCase {
    /// Renders the real macOS arrow and checks that its tip lands on the click point.
    func testRealArrowTipLandsOnClickPoint() throws {
        _ = NSApplication.shared
        let cursor = NSCursor.arrow
        let bitmap = try XCTUnwrap(cursor.image.tiffRepresentation.flatMap(CIImage.init(data:)))
        let screen = CGRect(x: 3440, y: 436, width: 1600, height: 900)
        let click = CGPoint(x: 3440 + 800, y: 436 + 450)
        let image = PointerImage.placed(bitmap, pointSize: cursor.image.size, hotspot: cursor.hotSpot,
                                        location: click, screenFrame: screen, sourceSize: screen.size)
        XCTAssertEqual(image.extent.width, cursor.image.size.width, accuracy: 1)
        XCTAssertEqual(image.extent.height, cursor.image.size.height, accuracy: 1)

        let width = 1600, height = 900
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        CIContext().render(image, toBitmap: &pixels, rowBytes: width * 4,
                           bounds: CGRect(x: 0, y: 0, width: width, height: height),
                           format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB))
        // Rows come back top first. The first solid pixel is the arrow's tip.
        var tip: (x: Int, y: Int)?
        for row in 0..<height where tip == nil {
            for column in 0..<width where pixels[(row * width + column) * 4 + 3] > 200 {
                tip = (column, row); break
            }
        }
        let found = try XCTUnwrap(tip)
        print("click (800, 450) top-left coords; drawn arrow tip (\(found.x), \(found.y))")
        XCTAssertEqual(Double(found.x), 800, accuracy: 3)
        XCTAssertEqual(Double(found.y), 450, accuracy: 3)
    }
}
