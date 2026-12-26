// Regenerate the "AJ" menu bar icons after upstream changes the artwork:
//   swift scripts/fork/menubar-icons.swift
import AppKit

let source = URL(fileURLWithPath: "Resources/MenuBarIcons")
let target = URL(fileURLWithPath: "scripts/fork/MenuBarIcons")
for style in ["buddy", "microphone", "remote", "waveform"] {
    for (suffix, scale) in [("", 1), ("@2x", 2)] {
        let name = "\(style)\(suffix).png"
        let data = try Data(contentsOf: source.appendingPathComponent(name))
        let original = NSBitmapImageRep(data: data)!.cgImage!
        let side = 22 * scale
        let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: side, pixelsHigh: side, bitsPerSample: 8,
            samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        bitmap.size = NSSize(width: 22, height: 22)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        let context = NSGraphicsContext.current!.cgContext
        context.draw(original, in: CGRect(x: 0, y: 0, width: 22, height: 22))
        // Template images only use alpha: clear a gap, then draw solid letters.
        context.clear(CGRect(x: 8.5, y: 0, width: 13.5, height: 9.5))
        NSAttributedString(string: "AJ", attributes: [
            .font: NSFont.systemFont(ofSize: 10, weight: .heavy),
            .foregroundColor: NSColor.black,
            .kern: -0.2,
        ]).draw(at: NSPoint(x: 9.3, y: -2))
        NSGraphicsContext.restoreGraphicsState()
        try bitmap.representation(using: .png, properties: [:])!
            .write(to: target.appendingPathComponent(name))
    }
}
