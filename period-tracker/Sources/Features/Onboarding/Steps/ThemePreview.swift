import SwiftUI

/// A small drawing of the Today screen in a theme, for the theme picker.
struct ThemePreview: View {
    let theme: HomeTheme
    let isSelected: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text("Period")
                        .font(Theme.Typeface.small)
                        .foregroundStyle(theme.subInk)
                    Text("Day 1")
                        .font(Theme.Typeface.hero(28))
                        .foregroundStyle(Theme.accent)
                    Text("Next ovulation: 14 days")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(theme.subInk)
                    Capsule()
                        .fill(Theme.accent)
                        .frame(width: 72, height: 20)
                        .overlay(Text("Period ends").font(Theme.Typeface.badge).foregroundStyle(Theme.onAccent))
                        .padding(.top, Theme.Spacing.xxs)
                    Mascot(pose: .welcome, size: 56)
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .fill(Theme.surface.opacity(0.9))
                        .frame(height: 44)
                        .padding(.horizontal, Theme.Spacing.xs)
                }
                .padding(.top, Theme.Spacing.lg)
                .frame(width: 150, height: Theme.Size.themePreview + 60)
                .background(theme.gradient, in: .rect(cornerRadius: Theme.Radius.row))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.row)
                        .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 3 : 1)
                }
                CheckMark(isOn: isSelected)
                    .padding(Theme.Spacing.xs)
            }
            Text(theme.title)
                .font(Theme.Typeface.callout.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
        }
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .animation(Motion.quick, value: isSelected)
    }
}
