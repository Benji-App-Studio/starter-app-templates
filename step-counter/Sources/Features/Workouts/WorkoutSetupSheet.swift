import SwiftUI

/// Pick the kind of workout and an optional goal.
struct WorkoutSetupSheet: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(Profile.self) private var profile
    @Environment(\.dismiss) private var dismiss
    let start: (WorkoutPlan) -> Void
    @State private var kind = WorkoutKind.walk
    @State private var goal = WorkoutGoalKind.open
    @State private var value = WorkoutGoalKind.open.defaultValue

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    SectionHeader(title: "Workout")
                    VStack(spacing: Theme.Spacing.xs) {
                        ForEach(WorkoutKind.allCases) { option in
                            ChoiceRow(title: option.title, symbol: option.symbol, isSelected: kind == option) {
                                kind = option
                            }
                        }
                    }
                    SectionHeader(title: "Goal")
                    Picker("Goal", selection: $goal) {
                        ForEach(WorkoutGoalKind.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if goal != .open {
                        ValueStepper(value: formatted, unit: unit,
                                     canDecrease: value > goal.range.lowerBound, canIncrease: value < goal.range.upperBound,
                                     decrease: { change(-goal.increment) }, increase: { change(goal.increment) })
                            .card()
                            .transition(.opacity)
                    } else {
                        Text("No target. Walk as long as you like and stop when you're done.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    if kind.tracksRoute {
                        Label("Your route is drawn with GPS while the workout runs.", systemImage: "location")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .padding(Theme.Spacing.gutter)
                .animation(Motion.gated(Motion.step, reduceMotion: reduceMotion), value: goal)
            }
            .background(Theme.background)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Start") {
                    start(WorkoutPlan(kind: kind, goal: goal, goalValue: value))
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.background)
            }
            .navigationTitle("New workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onChange(of: goal) { value = goal.defaultValue }
            .sensoryFeedback(.selection, trigger: kind)
            .sensoryFeedback(.selection, trigger: goal)
            .sensoryFeedback(.selection, trigger: value)
        }
    }

    private var formatted: String {
        goal == .distance ? value.formatted(.number.precision(.fractionLength(1))) : Int(value).formatted()
    }

    private var unit: String {
        switch goal {
        case .open: ""
        case .steps: "steps"
        case .calories: "kcal"
        case .minutes: "minutes"
        case .distance: profile.units.distanceSymbol
        }
    }

    private func change(_ delta: Double) {
        withAnimation(Motion.quick) {
            value = min(goal.range.upperBound, max(goal.range.lowerBound, value + delta))
        }
    }
}
