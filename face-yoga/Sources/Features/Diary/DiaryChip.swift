import SwiftUI

/// A round diary option with its name under it. Picked chips get the accent ring and a check.
struct DiaryChip: View {
    let option: DiaryOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                IconWell(symbol: option.symbol, art: option.icon, tint: option.tint, size: Theme.Size.diaryIcon)
                    .overlay { Circle().strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected) }
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.body)
                            .foregroundStyle(Theme.onAccent, Theme.accent)
                            .offset(x: 4, y: -4)
                            .scaleEffect(isSelected ? 1 : 0.6)
                            .opacity(isSelected ? 1 : 0)
                            .accessibilityHidden(true)
                    }
                Text(option.title)
                    .font(.caption)
                    .allowsTightening(true)
                    .minimumScaleFactor(0.85)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2, reservesSpace: true)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(option.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
