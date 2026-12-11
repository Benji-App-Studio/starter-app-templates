import SwiftUI

/// Step 6: workout days. They set the plan length, the reminders and which days can cost a heart.
struct DaysStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        StepScroll {
            StepTitle(title: "Which days will you work out?", subtitle: "Three days a week is a strong start. Only these days count toward your hearts.")
            WeekdayChips(days: $model.workoutDays)
            Text(summary)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .animation(Motion.quick, value: model.workoutDays.count)
        }
    }

    private var summary: String {
        let count = model.workoutDays.count
        return count == 1 ? "1 workout a week" : "\(count) workouts a week"
    }
}
