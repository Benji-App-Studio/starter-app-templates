import SwiftUI

/// Hairlines at 0, 50 and 100 percent behind the week bars.
struct GridLines: View {
    let plotHeight: CGFloat

    var body: some View {
        Canvas { context, size in
            for tick in [0.0, 0.5, 1.0] {
                let y = plotHeight * (1 - tick)
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y))
                line.addLine(to: CGPoint(x: size.width, y: y))
                let style = tick == 0 ? StrokeStyle(lineWidth: Theme.Line.hairline) : StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.gridDash)
                context.stroke(line, with: .color(Theme.hairline), style: style)
            }
        }
        .frame(height: plotHeight)
        .accessibilityHidden(true)
    }
}
