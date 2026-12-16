import SwiftUI

/// Draws the ticks for `TickBar`. Animatable, so the filled run grows tick by tick as `fraction`
/// animates.
struct TickCanvas: View, Animatable {
    var fraction: Double
    let fill: Color

    var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    var body: some View {
        let track = fill.opacity(0.28)
        let shown = fraction
        Canvas { context, size in
            let step = Theme.Stroke.tick + Theme.Stroke.tickGap
            let count = max(Int((size.width + Theme.Stroke.tickGap) / step), 1)
            let filled = Int((Double(count) * shown).rounded())
            for index in 0..<count {
                let x = CGFloat(index) * step
                let rect = CGRect(x: x, y: 0, width: Theme.Stroke.tick, height: size.height)
                context.fill(Path(roundedRect: rect, cornerRadius: Theme.Stroke.tick / 2),
                             with: .color(index < filled ? fill : track))
            }
        }
    }
}
