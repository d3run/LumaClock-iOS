import CoreGraphics
import XCTest
#if canImport(LumaClockCore)
@testable import LumaClockCore
#else
@testable import LumaClock
#endif

@MainActor
final class BrandMarkTests: XCTestCase {
    // MARK: - App icon

    func testAppIconIsTransparentWithVioletToBlueGradient() throws {
        let image = try XCTUnwrap(BrandIconRenderer.makeImage(canvas: 128))
        XCTAssertEqual(image.width, 128)
        XCTAssertEqual(image.height, 128)

        let side = 128
        let context = CGContext(
            data: nil,
            width: side,
            height: side,
            bitsPerComponent: 8,
            bytesPerRow: side * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
        let data = context.data!.assumingMemoryBound(to: UInt8.self)

        func alpha(_ x: Int, _ yFromTop: Int) -> Int {
            Int(data[(yFromTop * side + x) * 4 + 3])
        }

        // No squircle or card: the four corners and the centre of the dial stay clear.
        for (x, y) in [(0, 0), (side - 1, 0), (0, side - 1), (side - 1, side - 1)] {
            XCTAssertEqual(alpha(x, y), 0, "corner (\(x),\(y)) should be transparent")
        }
        XCTAssertEqual(alpha(side / 2, side / 2), 0, "the dial interior should be transparent")

        var violet = 0
        var blue = 0
        var cyan = 0
        var opaque = 0
        for index in stride(from: 0, to: side * side * 4, by: 4) {
            let r = Int(data[index])
            let g = Int(data[index + 1])
            let b = Int(data[index + 2])
            let a = Int(data[index + 3])
            if a > 200 { opaque += 1 }
            if r > 130, b > 200, g < 120 { violet += 1 }
            if b > 200, r < 110, g > 130, g < 200 { blue += 1 }
            if b > 210, r < 110, g >= 200 { cyan += 1 }
        }

        XCTAssertGreaterThan(opaque, 600, "the stopwatch line art should still cover the canvas")
        XCTAssertLessThan(opaque, side * side / 2, "the background should stay transparent, not opaque")
        XCTAssertGreaterThan(violet, 100, "bottom-left of the mark should stay violet")
        XCTAssertGreaterThan(blue, 200, "top-right of the mark should stay blue")
        XCTAssertGreaterThan(cyan, 10, "the gradient should reach cyan at its far end")
    }

    func testAppIconPNGExportProducesValidData() throws {
        let data = try XCTUnwrap(BrandIconRenderer.pngData(canvas: 64))
        XCTAssertEqual(Array(data.prefix(8)), [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A], "PNG signature")
    }

    func testDrawMarkFillsSquareCanvasCentred() throws {
        let side = 256
        let context = CGContext(
            data: nil,
            width: side,
            height: side,
            bitsPerComponent: 8,
            bytesPerRow: side * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        context.clear(CGRect(x: 0, y: 0, width: side, height: side))
        BrandIconRenderer.drawMark(in: context, size: CGSize(width: side, height: side))

        let data = context.data!.assumingMemoryBound(to: UInt8.self)
        var covered = 0
        var minX = side, maxX = 0, minY = side, maxY = 0
        for y in 0..<side {
            for x in 0..<side where data[(y * side + x) * 4 + 3] > 128 {
                covered += 1
                minX = min(minX, x)
                maxX = max(maxX, x)
                minY = min(minY, y)
                maxY = max(maxY, y)
            }
        }
        XCTAssertGreaterThan(covered, side * side / 12)
        // The mark is optically centred: its bounding box sits inside the canvas with
        // symmetric margins on the horizontal axis.
        let leftMargin = minX
        let rightMargin = side - 1 - maxX
        XCTAssertLessThan(abs(leftMargin - rightMargin), 12, "left=\(leftMargin) right=\(rightMargin)")
        XCTAssertGreaterThan(minY, 0)
        XCTAssertLessThan(maxY, side - 1)
    }

    // MARK: - Shared geometry

    func testBrandMarkGeometryFitsDeclaredBounds() {
        let r: CGFloat = 100
        let sw: CGFloat = 30
        let geometry = ClockBrandMark.geometry(radius: r)
        var paths: [CGPath] = [geometry.main, geometry.innerArc, geometry.crownStem, geometry.crownCap, geometry.minuteHand, geometry.hourHand, geometry.hub]
        paths.append(contentsOf: geometry.speedLines)
        paths.append(contentsOf: geometry.buttons)

        var bounds = CGRect.null
        for path in paths {
            XCTAssertFalse(path.isEmpty)
            bounds = bounds.union(path.boundingBoxOfPath)
        }
        XCTAssertGreaterThanOrEqual(bounds.minX, ClockBrandMark.minX * r - sw / 2 - 0.5, "bounds=\(bounds)")
        XCTAssertLessThanOrEqual(bounds.maxX, ClockBrandMark.maxX * r + sw / 2 + 0.5, "bounds=\(bounds)")
        XCTAssertGreaterThanOrEqual(bounds.minY, ClockBrandMark.minY * r - sw / 2 - 0.5, "bounds=\(bounds)")
        XCTAssertLessThanOrEqual(bounds.maxY, ClockBrandMark.maxY * r + sw / 2 + 0.5, "bounds=\(bounds)")
    }

    // MARK: - Color parsing

    func testRGBAColorHexAndLuminance() {
        XCTAssertEqual(RGBAColor(hex: 0xFF8000).hexString, "#FF8000")
        XCTAssertEqual(RGBAColor(hexString: "#63F5C9")?.hexString, "#63F5C9")
        XCTAssertNil(RGBAColor(hexString: "#12"))
        XCTAssertTrue(RGBAColor(hex: 0x15161A).isDark)
        XCTAssertFalse(RGBAColor(hex: 0xF7F3EA).isDark)
    }

    func testRGBInputParsingRules() {
        XCTAssertEqual(RGBInput.channel(" 255 "), 255)
        XCTAssertNil(RGBInput.channel("256"))
        XCTAssertNil(RGBInput.channel("abc"))
        XCTAssertEqual(RGBInput.color(red: "255", green: "128", blue: "0")?.hexString, "#FF8000")
        XCTAssertNil(RGBInput.color(red: "255", green: "", blue: "0"))
        XCTAssertEqual(RGBInput.color(hex: "#abc")?.hexString, "#AABBCC")
        XCTAssertEqual(RGBInput.exactColor(hex: "abc"), nil)
        XCTAssertEqual(RGBInput.exactColor(hex: "AABBCC")?.hexString, "#AABBCC")
    }
}
