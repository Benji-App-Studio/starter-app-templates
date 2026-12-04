import SwiftUI

/// Two weight lines over time: a crash diet that drops and swings back, and a steady plan.
struct ResultsCurveVisual: View {
    private let crash: [CGPoint] = [.init(x: 0, y: 0.85), .init(x: 0.25, y: 0.35), .init(x: 0.5, y: 0.55), .init(x: 0.75, y: 0.8), .init(x: 1, y: 0.88)]
    private let steady: [CGPoint] = [.init(x: 0, y: 0.85), .init(x: 0.3, y: 0.62), .init(x: 0.6, y: 0.4), .init(x: 1, y: 0.22)]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            DrawOnAppear { amount in
                ZStack {
                    TrimmedCurve(points: crash)
                        .trim(from: 0, to: amount)
                        .stroke(Theme.muted, style: StrokeStyle(lineWidth: Theme.Stroke.chart, lineCap: .round, dash: [6, 6]))
                    TrimmedCurve(points: steady)
                        .trim(from: 0, to: amount)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.chart + 1, lineCap: .round))
                }
            }
            .frame(height: Theme.Size.chart)
            HStack(spacing: Theme.Spacing.lg) {
                LegendDot(color: Theme.accent, title: "Your plan")
                LegendDot(color: Theme.muted, title: "Crash diet")
                Spacer()
                Text("Time →").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
            }
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Chart: a crash diet drops then swings back up; your plan goes down steadily.")
    }
}
