import CoreGraphics
import Foundation
import ImageIO
import LumaClockCore
import UniformTypeIdentifiers

/// Generates the opaque 1024 pt iOS app icon: the violet-to-cyan LumaClock mark on a
/// deep night gradient. Usage: `lumaclock-icongen <output.png>`.
let arguments = CommandLine.arguments
let outputPath = arguments.count > 1 ? arguments[1] : "AppIcon.png"
let canvas: CGFloat = 1024
let side = Int(canvas)

guard let space = CGColorSpace(name: CGColorSpace.sRGB),
      let context = CGContext(
          data: nil,
          width: side,
          height: side,
          bitsPerComponent: 8,
          bytesPerRow: 0,
          space: space,
          bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
      ) else {
    fatalError("Unable to create the icon bitmap context")
}

func rgb(_ hex: UInt32) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: 1
    )
}

// Deep night gradient: indigo at the top-left, graphite violet at the bottom-right,
// with a soft violet glow behind the dial so the mark reads at small sizes.
let backdropColors = [rgb(0x121524), rgb(0x1B2038), rgb(0x2A2038)] as CFArray
if let gradient = CGGradient(colorsSpace: space, colors: backdropColors, locations: [0, 0.55, 1]) {
    context.drawLinearGradient(
        gradient,
        start: CGPoint(x: 0, y: canvas),
        end: CGPoint(x: canvas, y: 0),
        options: []
    )
}
if let glow = CGGradient(
    colorsSpace: space,
    colors: [rgb(0x7A5BFF), rgb(0x7A5BFF)] as CFArray,
    locations: [0, 1]
) {
    let center = CGPoint(x: canvas * 0.5, y: canvas * 0.5)
    context.saveGState()
    context.setAlpha(0.22)
    context.drawRadialGradient(
        glow,
        startCenter: center,
        startRadius: 0,
        endCenter: center,
        endRadius: canvas * 0.52,
        options: []
    )
    context.restoreGState()
}

BrandIconRenderer.drawMark(in: context, size: CGSize(width: canvas, height: canvas))

guard let image = context.makeImage() else { fatalError("Unable to render the icon") }
let data = NSMutableData()
guard let destination = CGImageDestinationCreateWithData(
    data as CFMutableData,
    UTType.png.identifier as CFString,
    1,
    nil
) else {
    fatalError("Unable to create the PNG destination")
}
CGImageDestinationAddImage(destination, image, nil)
guard CGImageDestinationFinalize(destination) else { fatalError("Unable to encode the PNG") }
try (data as Data).write(to: URL(fileURLWithPath: outputPath))
print("Wrote \(outputPath) (\(side)×\(side))")
