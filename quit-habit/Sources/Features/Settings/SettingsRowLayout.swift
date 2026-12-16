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
    /// A lone chevron or arrow stays beside the title even at accessibility sizes.
    var keepsTrailingInline = false
    @ViewBuilder let trailing: Trailing
    /// Grows with Dynamic Type (capped) so the symbol stays inside its well at the largest sizes.
    @ScaledMetric(relativeTo: .callout) private var scaledWell = Theme.Size.settingsWell
    @Environment(\.dynamicTypeSize) private var typeSize

    private var well: CGFloat { min(scaledWell, Theme.Size.settingsWell * 1.4) }

    /// At accessibility sizes the value or control moves under the title so neither breaks mid-word.
    private var stacks: Bool { typeSize.isAccessibilitySize && !keepsTrailingInline }

    private var textLayout: AnyLayout {
        stacks
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
    }

    var body: some View {
        HStack(alignment: stacks ? .top : .center, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.callout)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(isDestructive ? Theme.danger : Theme.secondary)
                .frame(width: well, height: well)
                .background(isDestructive ? Theme.dangerWash : Theme.sunken, in: .circle)
                .accessibilityHidden(true)
            textLayout {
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
        }
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.settingsRow)
        .overlay(alignment: .bottom) {
            if showsDivider {
                Rectangle()
                    .fill(Theme.hairline)
                    .frame(height: Theme.Stroke.hairline)
                    .padding(.leading, well + Theme.Spacing.sm)
            }
        }
        .contentShape(.rect)
    }
}

extension SettingsRowLayout where Trailing == EmptyView {
    init(symbol: String, title: String, subtitle: String? = nil, isDestructive: Bool = false, showsDivider: Bool = true) {
        self.init(symbol: symbol, title: title, subtitle: subtitle, isDestructive: isDestructive, showsDivider: showsDivider, keepsTrailingInline: true) {
            EmptyView()
        }
    }
}
