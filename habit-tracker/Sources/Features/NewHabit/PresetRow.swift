import SwiftUI

/// One preset on the New Habit screen: a white row with the pastel icon, name, goal and a tinted +.
struct PresetRow: View {
    let preset: HabitPreset

    private var goalText: String {
        let unit = preset.unit.isEmpty ? "" : " \(preset.unit)"
        return preset.kind == .quit ? "At most \(preset.goal)\(unit) a day" : "\(preset.goal)\(unit) a day"
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            HabitIconTile(icon: preset.icon, color: preset.color, onSurface: true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(preset.name)
                    .font(Theme.Typeface.bodyMedium)
                    .foregroundStyle(Theme.ink)
                Text(goalText)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "plus")
                .font(Theme.Typeface.bodyStrong)
                .foregroundStyle(preset.color.solid)
                .frame(width: Theme.Size.cardTrailing, height: Theme.Size.cardTrailing)
                .background(preset.color.tint, in: .circle)
        }
        .padding(.leading, Theme.Spacing.sm)
        .padding(.trailing, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.cardMinHeight + Theme.Spacing.xxs)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the editor")
    }
}
