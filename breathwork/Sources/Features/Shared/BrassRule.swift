import SwiftUI

/// A brass rule in seconds. The pointer stands at the time; a thin mark shows the first time.
struct BrassRule: View {
    let seconds: Double
    var first: Double?

    /// The rule grows with a very long breath.
    private var end: Double { max(20, (seconds / 10).rounded(.up) * 10) }

    var body: some View {
        Canvas { context, size in
            let bar = CGRect(x: 0, y: 12, width: size.width, height: size.height - 12)
            context.fill(Path(roundedRect: bar, cornerRadius: 4),
                         with: .linearGradient(Gradient(colors: [Color(rgb: 0xE9CC87), Color(rgb: 0xC2923A)]),
                                               startPoint: bar.origin, endPoint: CGPoint(x: 0, y: bar.maxY)))
            let inset: CGFloat = 12, unit = (size.width - inset * 2) / end
            for second in 0...Int(end) where end <= 40 || second.isMultiple(of: 5) {
                let long = second.isMultiple(of: 5)
                var mark = Path()
                let x = inset + CGFloat(second) * unit
                mark.move(to: CGPoint(x: x, y: bar.minY))
                mark.addLine(to: CGPoint(x: x, y: bar.minY + (long ? 11 : 6)))
                context.stroke(mark, with: .color(Theme.cardInk.opacity(0.75)), lineWidth: 1)
                if long, end <= 40 || second.isMultiple(of: 10) {
                    context.draw(Text("\(second)").font(.system(size: 11, weight: .semibold)).foregroundStyle(Theme.cardInk),
                                 at: CGPoint(x: x, y: bar.maxY - 9))
                }
            }
            if let first {
                var mark = Path()
                mark.move(to: CGPoint(x: inset + min(end, first) * unit, y: 2))
                mark.addLine(to: CGPoint(x: inset + min(end, first) * unit, y: bar.minY + 12))
                context.stroke(mark, with: .color(Theme.secondary), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            let x = inset + min(end, seconds) * unit
            let pointer = Path { path in
                path.addLines([CGPoint(x: x - 7, y: 0), CGPoint(x: x + 7, y: 0), CGPoint(x: x, y: bar.minY + 10)])
                path.closeSubpath()
            }
            context.fill(pointer, with: .color(Theme.accent))
        }
        .frame(height: 46)
        .accessibilityHidden(true)
    }
}
