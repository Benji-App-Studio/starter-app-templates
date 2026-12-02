import SwiftUI

/// One window of the day under the plan dial: its colour on the dial, its name and length, and the
/// hours it covers.
struct PlanWindowLine: View {
    let title: String
    let hours: Int
    let from: Date
    let to: Date
    let swatch: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack(spacing: Theme.Spacing.xs) {
                Capsule()
                    .fill(swatch)
                    .frame(width: Theme.Size.swatch * 2, height: Theme.Size.swatch)
                Text("\(title), \(hours) \(hours == 1 ? "hour" : "hours")")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Text("\(FastFormat.time(from)) to \(FastFormat.time(to))")
                .font(Theme.Typeface.body)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
