import SwiftUI

/// One tile in the Profile grid: a tinted glyph, its name, and an optional count badge.
struct ProfileTile: View {
    let title: String
    let symbol: String
    let tint: Color
    var badge: Int = 0
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(systemName: symbol)
                    .font(Theme.Icon.large)
                    .foregroundStyle(tint)
                    .frame(width: Theme.Size.iconCell, height: Theme.Size.iconCell)
                    .background(tint.opacity(Theme.Opacity.tint), in: .rect(cornerRadius: Theme.Radius.table))
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 {
                            Text("\(badge)")
                                .font(Theme.Typeface.badge)
                                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, Theme.Spacing.xxs)
                                .background(Theme.record, in: .capsule)
                                .offset(x: Theme.Spacing.xs, y: -Theme.Spacing.xs)
                                .contentTransition(.numericText())
                        }
                    }
                Text(title)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.label)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .padding(.vertical, Theme.Spacing.xs)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(badge > 0 ? "\(title), \(badge) ready to claim" : title)
    }
}
