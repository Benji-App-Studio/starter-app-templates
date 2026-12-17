import SwiftUI

/// A choice on a log grid: the item's picture on a round plate with its name underneath. Picked,
/// the plate takes the accent ring and a tick; a medication shows its dose in place of the tick.
/// Names always get two lines of room so every row of the grid lines up.
struct ItemTile: View {
    let name: String
    let art: String?
    let symbol: String
    let isSelected: Bool
    var badge: String?
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                plate
                Text(name)
                    .font(Theme.Typeface.caption.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Theme.ink : Theme.muted)
                    .multilineTextAlignment(.center)
                    .lineLimit(2, reservesSpace: true)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: .infinity)
            }
            .padding(.vertical, Theme.Spacing.xxs)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .motion(Motion.quick, value: badge)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(badge.map { "\(name), \($0)" } ?? name)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var plate: some View {
        ZStack {
            Circle()
                .fill(isSelected ? Theme.plateSelected : Theme.plate)
            Circle()
                .strokeBorder(Theme.accent, lineWidth: Theme.Stroke.ring)
                .opacity(isSelected ? 1 : 0)
            ItemArt(art: art, symbol: symbol, size: Theme.Size.itemPlate * Theme.Size.itemArtScale,
                    tint: isSelected ? Theme.accent : Theme.muted)
                .scaleEffect(isSelected && !reduceMotion ? 1.06 : 1)
        }
        .frame(width: Theme.Size.itemPlate, height: Theme.Size.itemPlate)
        .overlay(alignment: .topTrailing) { marker }
    }

    @ViewBuilder
    private var marker: some View {
        if let badge {
            Text(badge)
                .font(Theme.Typeface.badge.monospacedDigit())
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.xs)
                .frame(minWidth: Theme.Size.itemBadge, minHeight: Theme.Size.itemBadge)
                .background(Theme.accent, in: .capsule)
                .overlay { Capsule().strokeBorder(Theme.background, lineWidth: Theme.Stroke.selected) }
                .offset(x: Theme.Spacing.xs, y: -Theme.Spacing.hair)
                .transition(.scale.combined(with: .opacity))
        } else if isSelected {
            Image(systemName: "checkmark")
                .font(Theme.Typeface.small.weight(.heavy))
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.itemBadge, height: Theme.Size.itemBadge)
                .background(Theme.accent, in: .circle)
                .overlay { Circle().strokeBorder(Theme.background, lineWidth: Theme.Stroke.selected) }
                .transition(.scale.combined(with: .opacity))
        }
    }
}
