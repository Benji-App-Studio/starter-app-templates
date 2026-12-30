import SwiftUI

/// How long a move and a rest last, in steps of five seconds. The level sets both at first; this
/// sheet changes them for every workout. Opens from a workout's page and from Settings.
struct TimesSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    GroupedRows {
                        stepper("Move", value: $model.moveSeconds, in: WorkoutTiming.workRange)
                        stepper("Rest", value: $model.restSeconds, in: WorkoutTiming.restRange)
                    }
                    Text("For every workout. Classic Seven is now about \(model.timing.minutes(moves: Workout.classic.exercises.count, rounds: 1)) minutes.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if model.hasOwnTimes {
                        SecondaryButton(title: "Use the \(model.level.title.lowercased()) times") {
                            model.moveSeconds = model.level.workSeconds
                            model.restSeconds = model.level.restSeconds
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
                .animation(Motion.quick, value: model.timing)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .navigationTitle("Move and rest times")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .sensoryFeedback(.selection, trigger: model.timing)
    }

    private func stepper(_ title: String, value: Binding<Int>, in range: ClosedRange<Int>) -> some View {
        Stepper(value: value, in: range, step: WorkoutTiming.step) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                Text("\(value.wrappedValue) seconds")
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityLabel(title)
        .accessibilityValue("\(value.wrappedValue) seconds")
    }
}
