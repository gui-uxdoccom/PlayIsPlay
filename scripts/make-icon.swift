// Draws the placeholder app icon. Usage: swift scripts/make-icon.swift <output.iconset>
// Then: iconutil -c icns <output.iconset> -o Resources/AppIcon.icns
import AppKit

func render(_ pixels: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(pixels) / 1024

    // macOS icon shape: rounded square inset from the canvas.
    let body = NSRect(x: 100 * s, y: 100 * s, width: 824 * s, height: 824 * s)
    let shape = NSBezierPath(roundedRect: body, xRadius: 185 * s, yRadius: 185 * s)
    NSGradient(colors: [NSColor(red: 0.36, green: 0.25, blue: 0.83, alpha: 1),
                        NSColor(red: 0.13, green: 0.10, blue: 0.38, alpha: 1)])!.draw(in: shape, angle: -90)

    // Play triangle followed by pause bars.
    NSColor.white.setFill()
    let play = NSBezierPath()
    play.move(to: NSPoint(x: 300 * s, y: 690 * s))
    play.line(to: NSPoint(x: 300 * s, y: 334 * s))
    play.line(to: NSPoint(x: 560 * s, y: 512 * s))
    play.close()
    play.lineJoinStyle = .round
    play.fill()
    for x in [600, 680] as [CGFloat] {
        NSBezierPath(roundedRect: NSRect(x: x * s, y: 334 * s, width: 48 * s, height: 356 * s),
                     xRadius: 16 * s, yRadius: 16 * s).fill()
    }
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let out = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
for (points, scale) in [(16, 1), (16, 2), (32, 1), (32, 2), (128, 1), (128, 2), (256, 1), (256, 2), (512, 1), (512, 2)] {
    let name = scale == 1 ? "icon_\(points)x\(points).png" : "icon_\(points)x\(points)@2x.png"
    try render(points * scale).write(to: out.appendingPathComponent(name))
}
