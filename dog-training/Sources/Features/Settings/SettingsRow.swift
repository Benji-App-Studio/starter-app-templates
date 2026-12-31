import SwiftUI

/// One Settings row in its section's card: the symbol in a soft disc, the title, an optional value
/// in muted, and a chevron when it leads somewhere. Callers wrap it in a Button or NavigationLink.
struct SettingsRow: View {
    let title: String
    let symbol: String
    var value: String?
    var tint: Color = Theme.accent
    var showsChevron = true
    var isDestructive = false

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            BadgeIcon(tint: isDestructive ? Theme.danger : tint) { Image(systemName: symbol) }
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(isDestructive ? Theme.danger : Theme.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let value {
                Text(value)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.trailing)
            }
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.optionHeight)
        .contentShape(.rect)
    }
}
