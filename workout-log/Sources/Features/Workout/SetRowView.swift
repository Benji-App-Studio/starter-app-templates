import SwiftUI

/// One line of the live set table: the set number (or PR), last session's matching set, weight, reps
/// and the check. Green runs across a checked row from its check. When a set was checked without
/// reps, a line under it says what is missing while the reps field takes the keyboard.
struct SetRowView: View {
    let set: WorkoutSet
    /// The matching set from the last session: shown in PREV, faintly in the fields, and used to fill blanks.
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
            HStack(spacing: Theme.Spacing.xxs) {
                setNumber
                Text(previous.map { Formats.set($0.weightKg, $0.reps, units) } ?? "–")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.field)
                    .frame(width: Theme.Size.previousColumn)
                    .accessibilityLabel(previous == nil ? "No previous set" : "Last time \(Formats.set(previous?.weightKg, previous?.reps, units))")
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
                .frame(maxWidth: Theme.Size.repsField)
                CheckCell(isDone: set.completed, setNumber: set.setNumber, action: onToggle)
            }
            // One line of figures: larger text would leave room for none of them.
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            if needsReps {
                Text("Add the reps for set \(set.setNumber), then check it off.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.danger)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, Theme.Size.setColumn + Theme.Spacing.xxs)
                    .transition(.opacity)
            }
        }
        // Inset to the card gutter so the columns line up with the exercise card above; the
        // success wash still runs the full width.
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xs)
        .background(alignment: .trailing) {
            // The green runs over the row from the check.
            GeometryReader { proxy in
                Rectangle()
                    .fill(Theme.successRow)
                    .frame(width: set.completed ? proxy.size.width : 0)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .animation(Motion.reduced(Motion.sweep, reduceMotion: reduceMotion), value: set.completed)
        .animation(reduceMotion ? nil : Motion.step, value: needsReps)
    }

    private var setNumber: some View {
        ZStack {
            if isRecord {
                RecordBadge()
                    .transition(.opacity)
            } else {
                Text(set.setNumber, format: .number)
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(set.completed ? Theme.ink : Theme.muted)
                    .frame(width: Theme.Size.setColumn - Theme.Spacing.xxs, height: Theme.Size.setColumn - Theme.Spacing.xxs)
                    .background(set.completed ? .clear : Theme.raised, in: .rect(cornerRadius: Theme.Radius.small))
                    .transition(.opacity)
            }
        }
        .frame(width: Theme.Size.setColumn)
        .animation(Motion.step, value: isRecord)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isRecord ? "Set \(set.setNumber), personal record" : "Set \(set.setNumber)")
    }

    private func setWeight(_ value: Double?) {
        set.weightKg = value.map(units.toKilograms)
    }

    private func setReps(_ value: Double?) {
        set.reps = value.map { Int($0.rounded()) }
    }
}
