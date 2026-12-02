import SwiftUI

/// The layout every Settings row shares: the symbol in a round sunken well (the app's well, as on
/// the slip sheet), the title and an optional line under it, something on the right, at least 56 pt
/// tall, with a hairline under it that starts where the text does.
struct SettingsRowLayout<Trailing: View>: View {
    let symbol: String
    let title: String
    var subtitle: String?
    var isDestructive = false
    var showsDivider = true
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.callout)
                .foregroundStyle(isDestructive ? Theme.danger : Theme.secondary)
                .frame(width: Theme.Size.settingsWell, height: Theme.Size.settingsWell)
                .background(isDestructive ? Theme.dangerWash : Theme.sunken, in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(isDestructive ? Theme.danger : Theme.ink)
                if let subtitle {
                    Text(subtitle)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.settingsRow)
        .overlay(alignment: .bottom) {
            if showsDivider {
                Rectangle()
                    .fill(Theme.hairline)
                    .frame(height: Theme.Stroke.hairline)
                    .padding(.leading, Theme.Size.settingsWell + Theme.Spacing.sm)
            }
        }
        .contentShape(.rect)
    }
}

extension SettingsRowLayout where Trailing == EmptyView {
    init(symbol: String, title: String, subtitle: String? = nil, isDestructive: Bool = false, showsDivider: Bool = true) {
        self.init(symbol: symbol, title: title, subtitle: subtitle, isDestructive: isDestructive, showsDivider: showsDivider) {
            EmptyView()
        }
    }
}
