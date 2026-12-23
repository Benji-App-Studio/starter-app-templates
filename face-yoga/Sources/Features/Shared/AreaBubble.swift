import SwiftUI

/// One face area as a round toggle: an outlined icon, a check badge when picked, the name under it.
struct AreaBubble: View {
    let area: FaceArea
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(systemName: area.symbol)
                    .font(.title2)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .accessibilityHidden(true)
                    .frame(width: Theme.Size.areaBubble, height: Theme.Size.areaBubble)
                    .background(isSelected ? Theme.accentSoft : Theme.surface, in: .circle)
                    .overlay {
                        Circle().strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
                    }
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Theme.onAccent, Theme.accent)
                            .scaleEffect(isSelected ? 1 : 0.6)
                            .opacity(isSelected ? 1 : 0)
                            .accessibilityHidden(true)
                    }
                Text(area.title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(minWidth: Theme.Size.areaBubble + Theme.Spacing.xs)
            .contentShape(.rect)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(area.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
