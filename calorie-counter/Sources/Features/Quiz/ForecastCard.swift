import SwiftUI

/// From the weight today to the goal: one line that draws itself, and the month it is likely to end in.
struct ForecastCard: View {
    let start: String
    let goal: String
    let date: Date
    let falls: Bool
    @State private var drawn = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("\(goal) around \(date.formatted(.dateTime.month(.wide).year()))")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            ForecastLine(falls: falls)
                .trim(from: 0, to: drawn || reduceMotion ? 1 : 0)
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .frame(height: 74)
                .padding(.vertical, Theme.Spacing.xs)
                .accessibilityHidden(true)
            HStack {
                Text("Today, \(start)")
                Spacer()
                Text(goal)
            }
            .font(Theme.Typeface.calloutStrong)
            .foregroundStyle(Theme.body)
            Text("This is an estimate from your pace. Bodies differ, and some weeks stand still.")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.muted)
        }
        .card()
        .onAppear { withAnimation(.smooth(duration: 1.1).delay(0.5)) { drawn = true } }
    }
}

private struct ForecastLine: Shape {
    let falls: Bool

    nonisolated func path(in rect: CGRect) -> Path {
        let from = CGPoint(x: rect.minX + 3, y: falls ? rect.minY : rect.maxY)
        let to = CGPoint(x: rect.maxX - 3, y: falls ? rect.maxY : rect.minY)
        return Path { path in
            path.move(to: from)
            path.addCurve(to: to, control1: CGPoint(x: rect.width * 0.42, y: from.y), control2: CGPoint(x: rect.width * 0.5, y: to.y))
        }
    }
}
