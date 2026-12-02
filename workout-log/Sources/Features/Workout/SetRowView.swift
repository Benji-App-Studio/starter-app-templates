import SwiftUI

/// One line of the live set table: the set number (or PR), weight, reps, done.
struct SetRowView: View {
    let set: WorkoutSet
    /// The matching set from the last session: shown faintly in the fields and used to fill blanks.
    let previous: SetValues?
    let units: WeightUnit
    /// True while this set beats the exercise's best from before today.
    let isRecord: Bool
    let onToggle: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ZStack {
                if isRecord {
                    RecordBadge()
                        .transition(.opacity)
                } else {
                    Text(set.setNumber, format: .number)
                        .font(Theme.Typeface.numeralSmall)
                        .foregroundStyle(set.completed ? Theme.accent : Theme.muted)
                        .transition(.opacity)
                }
            }
            .frame(width: Theme.Size.setColumn)
            .animation(Motion.badge, value: isRecord)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(isRecord ? "Set \(set.setNumber), personal record" : "Set \(set.setNumber)")

            Scrubber(
                value: set.weightKg.map(units.display),
                placeholder: previous?.weightKg.map(units.display),
                step: units.step,
                range: TrainingOptions.weightRange,
                fractionDigits: 1,
                label: "Set \(set.setNumber) weight in \(units.rawValue)",
                isDone: set.completed,
                onChange: setWeight
            )
            Scrubber(
                value: set.reps.map(Double.init),
                placeholder: previous?.reps.map(Double.init),
                step: 1,
                range: TrainingOptions.repsRange,
                fractionDigits: 0,
                label: "Set \(set.setNumber) reps",
                isDone: set.completed,
                onChange: setReps
            )
            CheckCell(isDone: set.completed, setNumber: set.setNumber, action: onToggle)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xs)
        .background(set.completed ? Theme.accentTint : .clear)
        .animation(reduceMotion ? nil : Motion.step, value: set.completed)
    }

    private func setWeight(_ value: Double?) {
        set.weightKg = value.map(units.toKilograms)
    }

    private func setReps(_ value: Double?) {
        set.reps = value.map { Int($0.rounded()) }
    }
}
