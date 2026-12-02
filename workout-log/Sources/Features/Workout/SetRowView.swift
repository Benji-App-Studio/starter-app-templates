import SwiftUI

/// One line of the live set table: the set number (or PR), weight, reps, done. When a set was checked
/// without reps, a line under it says what is missing while the reps field takes the keyboard.
struct SetRowView: View {
    let set: WorkoutSet
    /// The matching set from the last session: shown faintly in the fields and used to fill blanks.
    let previous: SetValues?
    let units: WeightUnit
    /// True while this set beats the exercise's best from before today.
    let isRecord: Bool
    /// True after a check was refused because the reps are missing, until they are filled in.
    let needsReps: Bool
    let focus: FocusState<SetField?>.Binding
    let onToggle: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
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
                    focus: focus,
                    field: SetField(set, .weight),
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
                    focus: focus,
                    field: SetField(set, .reps),
                    onChange: setReps
                )
                CheckCell(isDone: set.completed, setNumber: set.setNumber, action: onToggle)
            }
            if needsReps {
                Text("Add the reps for set \(set.setNumber), then check it off.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.danger)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, Theme.Size.setColumn + Theme.Spacing.xs)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xs)
        .background(set.completed ? Theme.accentTint : .clear)
        .animation(reduceMotion ? nil : Motion.step, value: set.completed)
        .animation(reduceMotion ? nil : Motion.step, value: needsReps)
    }

    private func setWeight(_ value: Double?) {
        set.weightKg = value.map(units.toKilograms)
    }

    private func setReps(_ value: Double?) {
        set.reps = value.map { Int($0.rounded()) }
    }
}
