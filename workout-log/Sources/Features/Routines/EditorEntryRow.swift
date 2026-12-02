import SwiftUI

/// One exercise in the routine editor: its place in the order, name and muscle, remove, and a sets
/// stepper (1 to 10).
struct EditorEntryRow: View {
    let number: Int
    let info: ExerciseInfo
    let targetSets: Int
    /// The editor's keyboard focus; this row's sets field is keyed by its exercise id.
    let focus: FocusState<String?>.Binding
    let onSetsChange: (Int) -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(number, format: .number)
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.iconCell, alignment: .leading)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(info.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text(info.muscle.rawValue)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Button("Remove \(info.name)", systemImage: "xmark", action: onRemove)
                    .labelStyle(.iconOnly)
                    .font(Theme.Icon.cell)
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
            }
            HStack(spacing: Theme.Spacing.sm) {
                Text("Sets")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Scrubber(
                    value: Double(targetSets),
                    placeholder: nil,
                    step: 1,
                    range: TrainingOptions.targetSetsRange,
                    fractionDigits: 0,
                    label: "\(info.name) sets",
                    focus: focus,
                    field: info.id
                ) { value in
                    onSetsChange(Int(value ?? 1))
                }
                .containerRelativeFrame(.horizontal) { width, _ in width * Theme.Size.setsStepperShare }
            }
        }
        .padding(Theme.Spacing.md)
    }
}
