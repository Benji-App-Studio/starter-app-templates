import SwiftUI

/// Step 6: workout days. They set the plan length, the reminders and which days can cost a heart.
struct DaysStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        StepScroll(title: "Which days will you work out?",
                   caption: "Only these days count toward your hearts. Three a week is a strong start.") {
            VStack(spacing: Theme.Spacing.md) {
                Text(summary)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                    .animation(Motion.quick, value: model.workoutDays.count)
                WeekdayChips(days: $model.workoutDays)
            }
        }
    }

    private var summary: String {
        let count = model.workoutDays.count
        return count == 1 ? "1 day a week" : "\(count) days a week"
    }
}
