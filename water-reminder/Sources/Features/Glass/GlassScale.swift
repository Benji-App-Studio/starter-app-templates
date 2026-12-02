import SwiftUI

/// The measuring scale printed beside Today's glass: a quarter, half and three quarters of the goal
/// in your unit, and the goal itself at the top, each level with the glass's own quarter marks.
/// It is drawn for `glassSize`, the size the glass beside it was actually laid out at, so the lines
/// meet the water at the right height. VoiceOver skips it: the glass already says the total and the goal.
struct GlassScale: View {
    let goalMl: Int
    let unit: VolumeUnit
    let glassSize: CGSize

    var body: some View {
        Canvas { context, size in
            let glass = GlassGeometry(size: glassSize)
            for level in [0.25, 0.5, 0.75, 1] {
                let y = glass.surfaceY(level: level)
                var tick = Path()
                tick.move(to: CGPoint(x: 0, y: y))
                tick.addLine(to: CGPoint(x: Theme.Size.scaleTick, y: y))
                let isGoal = level == 1
                context.stroke(
                    tick,
                    with: .color(isGoal ? Theme.secondary : Theme.muted),
                    style: StrokeStyle(lineWidth: Theme.Stroke.tick, lineCap: .round)
                )
                let label = Text(text(for: level))
                    .font(isGoal ? Theme.Typeface.scale.weight(.semibold) : Theme.Typeface.scale)
                    .monospacedDigit()
                    .foregroundStyle(isGoal ? Theme.ink : Theme.secondary)
                context.draw(label, at: CGPoint(x: Theme.Size.scaleTick + Theme.Spacing.xxs, y: y), anchor: .leading)
            }
        }
        .frame(width: Theme.Size.scaleWidth, height: glassSize.height)
        // The labels are printed on a fixed strip; past this size they would run off it, and at
        // accessibility sizes Today hides the strip (the line under the total says the same).
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
    }

    /// "575", "1,150", "1,725", then the goal with its unit, "2,300 ml". Quarters are rounded to
    /// 10 ml (or to the ounce) so the scale reads like one printed on a glass.
    private func text(for level: Double) -> String {
        guard level < 1 else { return Volume.amount(goalMl, in: unit) }
        let ml = Int((Double(goalMl) * level / 10).rounded()) * 10
        return Volume.value(ml, in: unit).formatted()
    }
}
