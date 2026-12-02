import SwiftUI

/// The chart's hour lines, dashed hairlines, and the usual start as a longer dashed line in the accent.
struct SkyGrid: View {
    let range: SkyRange
    let usualStart: Double?

    var body: some View {
        Canvas { context, size in
            for hour in range.ticks {
                context.stroke(
                    line(at: range.y(hour), width: size.width),
                    with: .color(Theme.hairline),
                    style: StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: Theme.Stroke.gridDash)
                )
            }
            if let usualStart {
                context.stroke(
                    line(at: range.y(usualStart), width: size.width),
                    with: .color(Theme.accent.opacity(Theme.Tint.usualLine)),
                    style: StrokeStyle(lineWidth: Theme.Stroke.selected, dash: Theme.Stroke.slotDash)
                )
            }
        }
        .accessibilityHidden(true)
    }

    private func line(at y: CGFloat, width: CGFloat) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: width, y: y))
        }
    }
}
