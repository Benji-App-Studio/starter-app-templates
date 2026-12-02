import SwiftUI

/// One exercise in the picker: its name, "Your exercise" for custom ones, and a round check.
struct PickerRow: View {
    let exercise: ExerciseInfo
    let isSelected: Bool
    let isAdded: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(exercise.name)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    if exercise.isCustom {
                        Text("Your exercise")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if isAdded {
                    Text("Added")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                } else {
                    Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                        .font(Theme.Icon.box)
                        .foregroundStyle(isSelected ? Theme.accent : Theme.hairline)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(isAdded)
        .opacity(isAdded ? Theme.Opacity.disabled : 1)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}
