import SwiftUI

/// A gently easing line from today's weight to the goal, with both ends labelled.
struct ProjectionChart: View {
    let start: Double
    let target: Double
    let metric: Bool
    let goalDate: Date

    private var points: [CGPoint] {
        let down = target <= start
        return [.init(x: 0, y: down ? 0.9 : 0.1), .init(x: 0.35, y: down ? 0.62 : 0.38), .init(x: 0.7, y: down ? 0.3 : 0.7), .init(x: 1, y: down ? 0.12 : 0.88)]
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            DrawOnAppear { amount in
                GeometryReader { proxy in
                    ZStack {
                        TrimmedCurve(points: points)
                            .trim(from: 0, to: amount)
                            .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.chart + 1, lineCap: .round))
                        label(Units.weight(start, metric: metric), color: Theme.muted)
                            .position(x: 36, y: proxy.size.height * (1 - points[0].y) - 18)
                        label(Units.weight(target, metric: metric), color: Theme.apricot)
                            .position(x: proxy.size.width - 36, y: proxy.size.height * (1 - points[3].y) - 18)
                            .opacity(amount)
                    }
                }
            }
            .frame(height: Theme.Size.chart - 20)
            HStack {
                Text("Today")
                Spacer()
                Text(goalDate.formatted(.dateTime.month(.abbreviated).day()))
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("From \(Units.weight(start, metric: metric)) today to \(Units.weight(target, metric: metric)) around \(goalDate.formatted(.dateTime.month(.wide).day()))")
    }

    private func label(_ text: String, color: Color) -> some View {
        Text(text)
            .font(Theme.Typeface.badge)
            .foregroundStyle(color == Theme.apricot ? Theme.onApricot : Theme.ink)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(color == Theme.apricot ? Theme.apricot : Theme.well, in: .capsule)
    }
}
