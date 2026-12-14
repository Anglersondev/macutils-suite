// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

// Renders the 600 × 400 Finder backdrop at 2×. Finder places the
// drag-and-drop icons at x 150 and 450, y 200 in make-dmg.sh.
// Usage: swift Tools/MakeDMGBackground.swift output.png [version]
import AppKit

// Window is 600×400 pt; render at 2× for Retina sharpness.
let scale: CGFloat = 2
let widthPt: CGFloat = 600, heightPt: CGFloat = 400
let px = Int(widthPt * scale), py = Int(heightPt * scale)

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "dmg-background.png"

guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: py,
                                 bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                 isPlanar: false, colorSpaceName: .deviceRGB,
                                 bytesPerRow: 0, bitsPerPixel: 0),
      let bitmap = NSGraphicsContext(bitmapImageRep: rep) else { exit(1) }
rep.size = NSSize(width: widthPt, height: heightPt)

// Draw in points with the origin at the top left, like the Finder window.
let cg = bitmap.cgContext
cg.scaleBy(x: scale, y: scale)
cg.translateBy(x: 0, y: heightPt)
cg.scaleBy(x: 1, y: -1)
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: true)

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255,
            green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255,
            alpha: alpha)
}

func label(_ text: String, at point: CGPoint, size: CGFloat,
           weight: NSFont.Weight, ink: UInt32) {
    text.draw(at: point, withAttributes: [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color(ink),
    ])
}

func line(from start: CGPoint, to end: CGPoint, ink: NSColor, width: CGFloat = 1) {
    let path = NSBezierPath()
    path.move(to: start)
    path.line(to: end)
    path.lineWidth = width
    path.lineCapStyle = .round
    ink.setStroke()
    path.stroke()
}

let version = CommandLine.arguments.count > 2 ? CommandLine.arguments[2] : "1.0"
let cobalt = color(0x174FE2)
color(0xF4F7FE).setFill()
NSBezierPath(rect: CGRect(x: 0, y: 0, width: widthPt, height: heightPt)).fill()

// The title and version share a single dark header, separate from Finder's icons.
let header = CGRect(x: 0, y: 0, width: widthPt, height: 112)
NSGradient(colors: [color(0x101E42), color(0x21448B)])?.draw(in: header, angle: 12)
let rule = CGRect(x: 28, y: 23, width: 24, height: 3)
color(0x7DB4FF).setFill()
NSBezierPath(roundedRect: rule, xRadius: 1.5, yRadius: 1.5).fill()
label("MacUtils Suite", at: CGPoint(x: 28, y: 32), size: 34, weight: .semibold, ink: 0xFFFFFF)
label("Install on your Mac", at: CGPoint(x: 30, y: 79), size: 13, weight: .medium, ink: 0xDEEAFF)

let versionLabel = "macOS  •  " + version
let versionFont = NSFont.monospacedSystemFont(ofSize: 11, weight: .medium)
let versionSize = versionLabel.size(withAttributes: [.font: versionFont])
let versionFrame = CGRect(x: widthPt - 28 - versionSize.width - 24, y: 40,
                          width: versionSize.width + 24, height: 26)
color(0xD4E5FF, 0.13).setFill()
NSBezierPath(roundedRect: versionFrame, xRadius: 13, yRadius: 13).fill()
versionLabel.draw(at: CGPoint(x: versionFrame.minX + 12, y: versionFrame.minY + 6), withAttributes: [
    .font: versionFont, .foregroundColor: color(0xDFEBFF),
])

// A continuous transfer lane connects the two real Finder icons.
let lane = NSBezierPath(roundedRect: CGRect(x: 28, y: 133, width: 544, height: 176),
                        xRadius: 20, yRadius: 20)
color(0xFFFFFF).setFill()
lane.fill()
color(0xC8D8FA).setStroke()
lane.stroke()

let routeY: CGFloat = 201
line(from: CGPoint(x: 221, y: routeY), to: CGPoint(x: 379, y: routeY), ink: color(0xC2D4FF), width: 2)
cobalt.setFill()
NSBezierPath(ovalIn: CGRect(x: 283, y: routeY - 17, width: 34, height: 34)).fill()
let white = color(0xFFFFFF)
line(from: CGPoint(x: 293, y: routeY), to: CGPoint(x: 307, y: routeY), ink: white, width: 2)
line(from: CGPoint(x: 302, y: routeY - 5), to: CGPoint(x: 307, y: routeY), ink: white, width: 2)
line(from: CGPoint(x: 302, y: routeY + 5), to: CGPoint(x: 307, y: routeY), ink: white, width: 2)

label("Drag MacUtils Suite to Applications.", at: CGPoint(x: 30, y: 330),
      size: 17, weight: .semibold, ink: 0x132859)
label("Arraste o MacUtils Suite para Aplicativos.", at: CGPoint(x: 30, y: 357),
      size: 12, weight: .regular, ink: 0x41577E)

NSGraphicsContext.restoreGraphicsState()

guard let data = rep.representation(using: .png, properties: [:]) else { exit(1) }
do {
    try data.write(to: URL(fileURLWithPath: out))
    print("dmg background written to \(out)")
} catch {
    print("failed: \(error)")
    exit(1)
}
