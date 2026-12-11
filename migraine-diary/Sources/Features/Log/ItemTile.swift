import SwiftUI

/// A tile on a log grid: symbol over a name, filled with the accent wash when picked. Medication
/// tiles carry the dose in a corner badge.
struct ItemTile: View {
    let name: String
    let symbol: String
    let isSelected: Bool
    var badge: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(systemName: symbol)
                    .font(.system(size: Theme.Size.tileIcon))
                    .symbolVariant(isSelected ? .fill : .none)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .frame(height: Theme.Size.tileIcon + Theme.Spacing.xxs)
                Text(name)
                    .font(Theme.Typeface.caption.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.85)
            }
            .padding(Theme.Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tile)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .overlay(alignment: .topTrailing) {
                if let badge {
                    Text(badge)
                        .font(Theme.Typeface.badge.monospacedDigit())
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs / 2)
                        .background(Theme.accent, in: .capsule)
                        .padding(Theme.Spacing.xxs)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .motion(Motion.quick, value: badge)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
