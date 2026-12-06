// Draws the app icon: a white 译 on a vermilion squircle, laid out on Apple's macOS icon grid
// (a 1024 canvas with an 824 body), and writes it as an .icns. Run it again only to change the icon:
//   swift make-icon.swift Resources/AppIcon.icns [preview.png]
import AppKit
import CoreText
import SwiftUI

let arguments = CommandLine.arguments
guard arguments.count >= 2 else {
    FileHandle.standardError.write("usage: swift make-icon.swift <out.icns> [preview.png]\n".data(using: .utf8)!)
    exit(2)
}
let output = URL(fileURLWithPath: arguments[1])
let preview = arguments.count >= 3 ? URL(fileURLWithPath: arguments[2]) : nil

/// The continuous-corner rounded square of macOS app icons (corner radius 185.4 on the 824 body). macOS 26 and
/// later shows an icon of exactly this shape as it is, and shrinks anything else onto a grey plate.
func squircle(in rect: CGRect) -> CGPath {
    RoundedRectangle(cornerRadius: rect.width * 185.4 / 824, style: .continuous).path(in: rect).cgPath
}

func color(_ hex: UInt32, alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

func glyphPath(_ character: String, fontName: String) -> CGPath {
    let font = CTFontCreateWithName(fontName as CFString, 512, nil)
    let characters = Array(character.utf16)
    var glyph = CGGlyph(0)
    guard CTFontGetGlyphsForCharacters(font, characters, &glyph, 1),
          let path = CTFontCreatePathForGlyph(font, glyph, nil) else {
        fatalError("no glyph for \(character) in \(fontName)")
    }
    return path
}

func render(pixels: Int) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    let context = NSGraphicsContext(bitmapImageRep: rep)!
    let cg = context.cgContext
    let scale = CGFloat(pixels) / 1024
    cg.scaleBy(x: scale, y: scale)

    let body = CGRect(x: 100, y: 100, width: 824, height: 824)
    let shape = squircle(in: body)

    // No shadow outside the body: macOS draws its own, and anything outside the shape gets the icon put on a plate.
    // Vermilion, lighter at the top.
    cg.saveGState()
    cg.addPath(shape)
    cg.clip()
    let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                              colors: [color(0xFF6A4D), color(0xE23A3F), color(0xBF1E33)] as CFArray,
                              locations: [0, 0.5, 1])!
    cg.drawLinearGradient(gradient, start: CGPoint(x: 512, y: 924), end: CGPoint(x: 512, y: 100), options: [])
    cg.restoreGState()

    // 译, centred on its own outline rather than the font's line box.
    let glyph = glyphPath("译", fontName: "PingFangSC-Semibold")
    let bounds = glyph.boundingBoxOfPath
    let size = 824 * 0.54 / max(bounds.width, bounds.height)
    var transform = CGAffineTransform(translationX: 512, y: 512)
        .scaledBy(x: size, y: size)
        .translatedBy(x: -bounds.midX, y: -bounds.midY)
    let placed = glyph.copy(using: &transform)!
    cg.saveGState()
    // Shadow offsets and blur are in pixels, not affected by the scale.
    cg.setShadow(offset: CGSize(width: 0, height: -6 * scale), blur: 14 * scale, color: color(0x7A0F1C, alpha: 0.35))
    cg.addPath(placed)
    cg.setFillColor(color(0xFFFFFF))
    cg.fillPath()
    cg.restoreGState()

    context.flushGraphics()
    return rep
}

let sizes: [(Int, String)] = [
    (16, "16x16"), (32, "16x16@2x"), (32, "32x32"), (64, "32x32@2x"), (128, "128x128"),
    (256, "128x128@2x"), (256, "256x256"), (512, "256x256@2x"), (512, "512x512"), (1024, "512x512@2x"),
]
let work = FileManager.default.temporaryDirectory.appendingPathComponent("AppIcon-\(UUID().uuidString)")
let iconset = work.appendingPathComponent("AppIcon.iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: work) }

for (pixels, name) in sizes {
    let png = render(pixels: pixels).representation(using: .png, properties: [:])!
    try png.write(to: iconset.appendingPathComponent("icon_\(name).png"))
}
if let preview {
    try render(pixels: 1024).representation(using: .png, properties: [:])!.write(to: preview)
}

try FileManager.default.createDirectory(at: output.deletingLastPathComponent(), withIntermediateDirectories: true)
let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", output.path]
try iconutil.run()
iconutil.waitUntilExit()
guard iconutil.terminationStatus == 0 else { fatalError("iconutil failed") }
print("wrote \(output.path)")
