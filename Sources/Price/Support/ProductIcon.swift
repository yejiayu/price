import AppKit
import SwiftUI

enum ProductIcon {
    static func appImage(size: CGFloat = 256) -> NSImage {
        let rect = NSRect(x: 0, y: 0, width: size, height: size)
        let image = NSImage(size: rect.size)

        image.lockFocus()
        defer { image.unlockFocus() }

        let bg = NSBezierPath(
            roundedRect: rect.insetBy(dx: size * 0.04, dy: size * 0.04),
            xRadius: size * 0.24,
            yRadius: size * 0.24
        )
        let gradient = NSGradient(colors: [
            NSColor(calibratedRed: 0.16, green: 0.46, blue: 0.89, alpha: 1),
            NSColor(calibratedRed: 0.09, green: 0.17, blue: 0.28, alpha: 1)
        ])
        gradient?.draw(in: bg, angle: -45)

        NSColor.white.withAlphaComponent(0.20).setStroke()
        bg.lineWidth = max(2, size * 0.02)
        bg.stroke()

        let text = "P" as NSString
        let font = NSFont.monospacedSystemFont(ofSize: size * 0.50, weight: .bold)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor.white.withAlphaComponent(0.95)
        ]
        let textSize = text.size(withAttributes: attrs)
        let textRect = NSRect(
            x: (size - textSize.width) / 2,
            y: (size - textSize.height) / 2 - size * 0.03,
            width: textSize.width,
            height: textSize.height
        )
        text.draw(in: textRect, withAttributes: attrs)

        return image
    }
}

struct ProductMarkView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.16, green: 0.46, blue: 0.89), Color(red: 0.09, green: 0.17, blue: 0.28)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("P")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.94))
                .offset(y: -0.2)
        }
        .frame(width: 15, height: 15)
        .overlay(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .stroke(.white.opacity(0.2), lineWidth: 1)
        )
    }
}
