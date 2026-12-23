import SwiftUI

/// Pick the kind of workout and an optional goal.
struct WorkoutSetupSheet: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(Profile.self) private var profile
    @Environment(\.dismiss) private var dismiss
    let start: (WorkoutPlan) -> Void
    @State private var kind = WorkoutKind.walk
    @State private var goal = WorkoutGoalKind.open
    @State private var values = Dictionary(uniqueKeysWithValues: WorkoutGoalKind.allCases.map { ($0, $0.defaultValue) })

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
                    ChoiceRow(title: "Open goal", symbol: WorkoutGoalKind.open.symbol, isSelected: goal == .open) {
                        goal = .open
                    }
                    Text("Or set a goal and watch its bar fill while you go.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(spacing: Theme.Spacing.xs) {
                        ForEach(WorkoutGoalKind.allCases.filter { $0 != .open }) { option in
                            let current = values[option] ?? option.defaultValue
                            WorkoutGoalRow(symbol: option.symbol, title: option.title,
                                           value: formatted(current, for: option),
                                           isSelected: goal == option,
                                           canDecrease: current > option.range.lowerBound,
                                           canIncrease: current < option.range.upperBound,
                                           select: { goal = option },
                                           decrease: { change(option, by: -option.increment) },
                                           increase: { change(option, by: option.increment) })
                        }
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
                    start(WorkoutPlan(kind: kind, goal: goal, goalValue: values[goal] ?? goal.defaultValue))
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
            .sensoryFeedback(.selection, trigger: kind)
            .sensoryFeedback(.selection, trigger: goal)
            .sensoryFeedback(.selection, trigger: values)
        }
    }

    private func formatted(_ value: Double, for kind: WorkoutGoalKind) -> String {
        switch kind {
        case .open: ""
        case .steps: "\(Int(value).formatted()) steps"
        case .calories: "\(Int(value).formatted()) kcal"
        case .minutes: "\(Int(value)) min"
        case .distance: "\(value.formatted(.number.precision(.fractionLength(1)))) \(profile.units.distanceSymbol)"
        }
    }

    /// A press on − or + also picks that goal.
    private func change(_ kind: WorkoutGoalKind, by delta: Double) {
        let current = values[kind] ?? kind.defaultValue
        withAnimation(Motion.quick) {
            values[kind] = min(kind.range.upperBound, max(kind.range.lowerBound, current + delta))
            goal = kind
        }
    }
}
