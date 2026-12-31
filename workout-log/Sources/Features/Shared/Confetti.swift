import SwiftUI

/// A one-shot shower of paper bits behind a celebration: drawn in a Canvas, seeded so it looks the
/// same each time, and still (no fall) under Reduce Motion.
struct Confetti: View {
    var colors: [Color] = [Theme.accent, Theme.gold, Theme.select, Theme.protein, Theme.carbs]
    var count = 46
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The bits fall once the page has arrived.
    @State private var start = Date.now.addingTimeInterval(0.5)

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let elapsed = reduceMotion ? Motion.confettiFall : max(context.date.timeIntervalSince(start), 0)
            Canvas { canvas, size in
                for index in 0..<count {
                    draw(index, elapsed: elapsed, in: &canvas, size: size)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func draw(_ index: Int, elapsed: Double, in canvas: inout GraphicsContext, size: CGSize) {
        let seed = Double(index) * 7.31
        let x = fract(sin(seed) * 43_758.5) * size.width
        let restY = (0.08 + fract(sin(seed * 1.7) * 12_345.6) * 0.84) * size.height
        let delay = fract(sin(seed * 2.3) * 9_871.1) * 0.35
        let t = min(max((elapsed - delay) / Motion.confettiFall, 0), 1)
        let eased = 1 - pow(1 - t, 3)
        let y = -24 + (restY + 24) * eased
        let sway = sin(elapsed * 2 + seed) * 6 * (1 - t)
        let spin = Angle.degrees(fract(sin(seed * 3.1) * 777.7) * 360 + (1 - t) * 240)
        let side = 5 + fract(sin(seed * 4.9) * 555.5) * 6
        let isStar = index % 7 == 0
        var bit = canvas
        bit.translateBy(x: x + sway, y: y)
        bit.rotate(by: spin)
        bit.opacity = t == 0 ? 0 : 1
        let color = colors[index % colors.count]
        if isStar {
            bit.draw(Text(Image(systemName: "star.fill")).font(.system(size: side * 1.8)).foregroundStyle(color),
                     at: .zero)
        } else {
            let rect = CGRect(x: -side / 2, y: -side / 4, width: side, height: index % 3 == 0 ? side : side / 2)
            bit.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(color))
        }
    }

    private func fract(_ value: Double) -> Double { value - value.rounded(.down) }
}
