import SwiftUI

/// A friend in a swim ring on a strip of water, as a small still picture. Without a friend the ring waits alone.
struct FloatingFriend: View {
    let critter: Critter?
    var waterLine: CGFloat = 0.74
    /// The friend's height, as a part of the picture's.
    var scale: CGFloat = 1.02
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Canvas { context, size in
            let colors = WaterColors(scheme)
            let line = size.height * waterLine
            let height = size.height * scale
            context.fill(wave(line - 3, size), with: .color(colors.back))
            context.fill(wave(line, size), with: .color(colors.top))
            let fit = critter?.float ?? FloatFit()
            var layer = context
            layer.translateBy(x: size.width / 2, y: line)
            let ring = SwimRing(half: height * fit.ring)
            if fit.hasRing { ring.paintBack(layer) }
            if let critter {
                let image = context.resolve(Image(critter.imageName))
                let width = height * image.size.width / max(image.size.height, 1)
                layer.draw(image, in: CGRect(x: -width * fit.center, y: -height * fit.waist, width: width, height: height))
            }
            if fit.hasRing { ring.paintFront(layer) }
            context.fill(wave(line + 3, size), with: .color(colors.top.opacity(0.5)))
        }
        .accessibilityHidden(true)
    }

    private func wave(_ y: CGFloat, _ size: CGSize) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 0, y: size.height))
            for i in 0...20 {
                let x = CGFloat(i) / 20
                path.addLine(to: CGPoint(x: x * size.width, y: y + sin(x * 7) * 1.6))
            }
            path.addLine(to: CGPoint(x: size.width, y: size.height))
            path.closeSubpath()
        }
    }
}
