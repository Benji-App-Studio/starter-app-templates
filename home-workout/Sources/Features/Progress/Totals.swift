import SwiftUI

/// Lifetime totals: workouts, active minutes, and estimated energy.
struct Totals: View {
    let sessions: [WorkoutSession]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let seconds = sessions.reduce(0) { $0 + $1.seconds }
        let minutes = Int((Double(seconds) / 60).rounded())
        let calories = sessions.reduce(0) { $0 + $1.calories }
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.sm))
        layout {
            stat("\(sessions.count)", "workouts")
            stat("\(minutes)", "active min")
            stat("\(calories)", "kcal, about")
        }
        .card()
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(Theme.Typeface.stat)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
