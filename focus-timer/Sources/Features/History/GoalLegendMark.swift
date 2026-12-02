import SwiftUI

/// A short dashed rule, the same as the goal line in the week chart, for its legend.
struct GoalLegendMark: View {
    var body: some View {
        Canvas { context, size in
            var line = Path()
            line.move(to: CGPoint(x: 0, y: size.height / 2))
            line.addLine(to: CGPoint(x: size.width, y: size.height / 2))
            context.stroke(
                line,
                with: .color(Theme.secondary),
                style: StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: Theme.Size.goalDash)
            )
        }
        .frame(width: Theme.Size.goalLegend.width, height: Theme.Size.goalLegend.height)
    }
}
