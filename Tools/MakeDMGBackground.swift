// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

// Renders the installer (DMG) window background in the MacUtils Suite look:
// a light mint page, the four-tile badge beside the name, a soft card under
// each icon, three teal chevrons pointing to Applications, and a short note
// for the first launch. Finder places the two icons on top of this image, at
// (150, 200) and (450, 200) in a 600×400 window, 128 points each.
// Usage: swift Tools/MakeDMGBackground.swift <output.png>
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

func drawCentered(_ text: String, top: CGFloat, attributes: [NSAttributedString.Key: Any]) {
    let size = text.size(withAttributes: attributes)
    text.draw(at: NSPoint(x: ((widthPt - size.width) / 2).rounded(), y: top), withAttributes: attributes)
}

/// The app's badge: the brand squircle with its four tiles, all vectors.
func drawBadge(in rect: CGRect) {
    let side = rect.width
    let body = NSBezierPath(roundedRect: rect, xRadius: side * 0.225, yRadius: side * 0.225)
    NSGraphicsContext.saveGraphicsState()
    body.addClip()
    // Flipped, so 90° runs from the top edge down.
    NSGradient(colors: [color(0x1CB09B), color(0x0F8475), color(0x0A6157)])?.draw(in: rect, angle: 90)
    NSGraphicsContext.restoreGraphicsState()
    let edge = NSBezierPath(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5),
                            xRadius: side * 0.225, yRadius: side * 0.225)
    edge.lineWidth = 1
    color(0xFFFFFF, 0.22).setStroke()
    edge.stroke()

    let tiles = side * 0.53
    let gap = tiles * 0.0926
    let cell = (tiles - gap) / 2
    let radius = cell * 0.28
    let origin = CGPoint(x: rect.minX + (side - tiles) / 2, y: rect.minY + (side - tiles) / 2)
    let near = origin.x, far = origin.x + cell + gap
    let top = origin.y, bottom = origin.y + cell + gap
    color(0xFFFFFF).setFill()
    NSBezierPath(roundedRect: CGRect(x: near, y: top, width: cell, height: cell),
                 xRadius: radius, yRadius: radius).fill()
    NSBezierPath(roundedRect: CGRect(x: far, y: bottom, width: cell, height: cell),
                 xRadius: radius, yRadius: radius).fill()
    color(0xA6EADF).setFill()
    NSBezierPath(ovalIn: CGRect(x: far, y: top, width: cell, height: cell)).fill()
    NSBezierPath(roundedRect: CGRect(x: near, y: bottom, width: cell, height: cell),
                 xRadius: radius, yRadius: radius).fill()
}

let full = NSRect(x: 0, y: 0, width: widthPt, height: heightPt)

// Page: near white at the top, a breath of mint at the bottom.
NSGradient(colors: [color(0xFBFDFC), color(0xEAF3F1)])?.draw(in: full, angle: 90)

// Badge and name, centered as one group.
let title = "MacUtils Suite"
let titleAttributes: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 22, weight: .bold),
    .foregroundColor: color(0x12312C),
]
let titleSize = title.size(withAttributes: titleAttributes)
let badgeSide: CGFloat = 30
let groupWidth = badgeSide + 10 + titleSize.width
let groupX = ((widthPt - groupWidth) / 2).rounded()
let titleTop: CGFloat = 37
drawBadge(in: CGRect(x: groupX, y: (titleTop + (titleSize.height - badgeSide) / 2).rounded(),
                     width: badgeSide, height: badgeSide))
title.draw(at: NSPoint(x: groupX + badgeSide + 10, y: titleTop), withAttributes: titleAttributes)

drawCentered("Arraste o app para Aplicativos  ·  Drag the app to Applications", top: 80, attributes: [
    .font: NSFont.systemFont(ofSize: 12.5, weight: .regular),
    .foregroundColor: color(0x55706B),
])

// A soft card under each icon and its name.
for centerX in [CGFloat(150), 450] {
    let card = CGRect(x: centerX - 84, y: 126, width: 168, height: 182)
    let path = NSBezierPath(roundedRect: card, xRadius: 30, yRadius: 30)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = color(0x0A3A34, 0.08)
    shadow.shadowBlurRadius = 18
    // Shadow offsets ignore the flip: negative height falls below the card.
    shadow.shadowOffset = NSSize(width: 0, height: -6)
    shadow.set()
    color(0xFFFFFF, 0.8).setFill()
    path.fill()
    NSGraphicsContext.restoreGraphicsState()
    path.lineWidth = 1
    color(0x0E7C70, 0.10).setStroke()
    path.stroke()
}

// Three chevrons, fading in toward Applications.
let arrowY: CGFloat = 200
for (centerX, alpha) in [(CGFloat(272), CGFloat(0.30)), (300, 0.6), (328, 1.0)] {
    let chevron = NSBezierPath()
    chevron.lineWidth = 5
    chevron.lineCapStyle = .round
    chevron.lineJoinStyle = .round
    chevron.move(to: NSPoint(x: centerX - 7, y: arrowY - 13))
    chevron.line(to: NSPoint(x: centerX + 7, y: arrowY))
    chevron.line(to: NSPoint(x: centerX - 7, y: arrowY + 13))
    color(0x0E7C70, alpha).setStroke()
    chevron.stroke()
}

// The first launch of an app from outside the App Store can stop at
// Gatekeeper; this says where the button to continue lives.
let noteAttributes: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 10.5, weight: .regular),
    .foregroundColor: color(0x6B807C),
]
drawCentered("Primeira vez? Se o macOS bloquear, abra Ajustes do Sistema > Privacidade e Segurança > Abrir Mesmo Assim.",
             top: 341, attributes: noteAttributes)
drawCentered("First time? If macOS blocks it, open System Settings > Privacy & Security > Open Anyway.",
             top: 357, attributes: noteAttributes)

NSGraphicsContext.restoreGraphicsState()

guard let data = rep.representation(using: .png, properties: [:]) else { exit(1) }
do {
    try data.write(to: URL(fileURLWithPath: out))
    print("dmg background written to \(out)")
} catch {
    print("failed: \(error)")
    exit(1)
}
