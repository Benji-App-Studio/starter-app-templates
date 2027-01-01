import SwiftUI

/// One habit to add: its picture, its name, and how much a day.
struct PresetRow: View {
    let preset: HabitPreset

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            StampIcon(icon: preset.icon, ink: preset.color, size: Theme.Size.iconLarge)
            VStack(alignment: .leading, spacing: 1) {
                Text(preset.name)
                    .font(Theme.Typeface.name)
                    .foregroundStyle(Theme.ink)
                Text(preset.amountText)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            Image(systemName: "plus")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.ink)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: 72)
        .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
