import SwiftUI

/// One preset on the New Habit screen: its pastel row with icon, name, goal and a +.
struct PresetRow: View {
    let preset: HabitPreset

    private var goalText: String {
        let unit = preset.unit.isEmpty ? "" : " \(preset.unit)"
        return preset.kind == .quit ? "At most \(preset.goal)\(unit) a day" : "\(preset.goal)\(unit) a day"
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            HabitIconTile(icon: preset.icon, color: preset.color)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(preset.name)
                    .font(Theme.Typeface.bodyStrong)
                    .foregroundStyle(Theme.ink)
                Text(goalText)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "plus")
                .font(Theme.Typeface.bodyStrong)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.cardButton, height: Theme.Size.cardButton)
                .background(Theme.surface.opacity(0.8), in: .circle)
        }
        .padding(Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.cardMinHeight)
        .background(preset.color.tint, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the editor")
    }
}
