import SwiftUI

/// The layout every Settings row shares: a fixed symbol column, the title with an optional quieter
/// line under it, and something on the right. At least 52 pt tall, full width.
struct SettingsLine<Trailing: View>: View {
    let title: String
    var detail: String?
    let symbol: String
    var isDestructive = false
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.body)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(isDestructive ? Theme.danger : Theme.accent)
                .frame(width: Theme.Size.settingsSymbol)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(isDestructive ? Theme.danger : Theme.ink)
                if let detail {
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
        .contentShape(.rect)
    }
}

extension SettingsLine where Trailing == EmptyView {
    init(title: String, detail: String? = nil, symbol: String, isDestructive: Bool = false) {
        self.init(title: title, detail: detail, symbol: symbol, isDestructive: isDestructive) { EmptyView() }
    }
}
