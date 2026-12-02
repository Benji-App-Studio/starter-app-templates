import SwiftUI

/// A sun or moon over a horizon whose place follows the chosen check-in time. `@Animatable`, so a
/// new answer moves the sun along the sky instead of jumping.
@Animatable
struct SkyArc: View {
    var angle: Double
    @AnimatableIgnored var isNight: Bool
    @AnimatableIgnored var tone: Mood

    var body: some View {
        Canvas { context, size in
            let horizon = size.height - SkyMetrics.horizonInset
            let radius = size.width * SkyMetrics.radiusShare
            let centerX = size.width / 2
            var arc = Path()
            arc.addArc(center: CGPoint(x: centerX, y: horizon), radius: radius, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
            context.stroke(arc, with: .color(Theme.hairline), style: StrokeStyle(lineWidth: SkyMetrics.arcWidth, lineCap: .round, dash: SkyMetrics.dashes))
            var line = Path()
            line.move(to: CGPoint(x: Theme.Spacing.sm, y: horizon))
            line.addLine(to: CGPoint(x: size.width - Theme.Spacing.sm, y: horizon))
            context.stroke(line, with: .color(Theme.muted.opacity(SkyMetrics.horizonOpacity)), lineWidth: SkyMetrics.horizonWidth)

            let radians = angle * .pi / 180
            let sun = CGPoint(x: centerX + radius * cos(radians), y: horizon + radius * sin(radians))
            let r = SkyMetrics.sun
            context.fill(Path(ellipseIn: CGRect(x: sun.x - r, y: sun.y - r, width: r * 2, height: r * 2)), with: .color(Theme.mood(tone)))
            if isNight {
                let bite = r * SkyMetrics.biteShare
                context.fill(Path(ellipseIn: CGRect(x: sun.x + SkyMetrics.biteOffset.x - bite, y: sun.y + SkyMetrics.biteOffset.y - bite, width: bite * 2, height: bite * 2)), with: .color(Theme.paper))
                for offset in SkyMetrics.stars {
                    let star = CGRect(x: sun.x + offset.x - SkyMetrics.star, y: sun.y + offset.y - SkyMetrics.star, width: SkyMetrics.star * 2, height: SkyMetrics.star * 2)
                    context.fill(Path(ellipseIn: star), with: .color(Theme.muted))
                }
            }
        }
        .frame(height: SkyMetrics.height)
        .accessibilityHidden(true)
    }
}
