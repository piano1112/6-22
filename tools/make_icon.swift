import AppKit

// 1024x1024 app icon: 8 bars, day (06) -> night (22). No transparency, square corners (iOS masks it).
let size = 1024
let out = CommandLine.arguments[1]

func hex(_ s: String) -> CGColor {
    let v = Int(s, radix: 16)!
    return CGColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255,
                   green: CGFloat((v >> 8) & 0xFF) / 255,
                   blue: CGFloat(v & 0xFF) / 255, alpha: 1)
}

let background = "F7F4EE"
// Real sky by time: dawn, morning, late morning, noon, afternoon, early dusk, dusk, night
let bars = ["D2E8F5", "A8D8F4", "6FBDEE", "3F9FE4", "4F8FD0", "7C78BE", "9A5A93", "1F2A5C"]

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                    space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!

ctx.setFillColor(hex(background))
ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))

let barX: CGFloat = 208, barW: CGFloat = 608, barH: CGFloat = 72, gap: CGFloat = 32, top: CGFloat = 112
for (i, color) in bars.enumerated() {
    // CoreGraphics origin is bottom-left, so flip y to draw top-down.
    let yTop = top + CGFloat(i) * (barH + gap)
    let rect = CGRect(x: barX, y: CGFloat(size) - yTop - barH, width: barW, height: barH)
    ctx.addPath(CGPath(roundedRect: rect, cornerWidth: 24, cornerHeight: 24, transform: nil))
    ctx.setFillColor(hex(color))
    ctx.fillPath()
}

let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
