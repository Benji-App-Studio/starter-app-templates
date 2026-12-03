import SwiftUI

/// One settings row on the page: a symbol in a fixed column, the title with an optional line under
/// it, and whatever sits on the right (a value, a symbol, a control). At least 44 pt tall.
struct SettingsLine<Trailing: View>: View {
    let title: String
    var detail: String?
    let systemImage: String
    /// Ink for ordinary rows, `Theme.danger` for rows that delete data.
    var tone: Color = Theme.ink
    /// False when the trailing control carries its own label for VoiceOver (the theme picker).
    var combinesForAccessibility = true
    @ViewBuilder let trailing: Trailing
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: systemImage)
                .font(Theme.Typeface.body)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(tone == Theme.ink ? Theme.muted : tone)
                .frame(width: Theme.Size.symbolColumn)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(tone)
                    if let detail {
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityHidden(!combinesForAccessibility)
                // At the largest sizes the value moves under the title, so the title keeps the width.
                if dynamicTypeSize.isAccessibilitySize {
                    trailing
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !dynamicTypeSize.isAccessibilitySize {
                trailing
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.tapTarget)
        .contentShape(.rect)
        .accessibilityElement(children: combinesForAccessibility ? .combine : .contain)
    }
}

extension SettingsLine where Trailing == SettingsValue {
    /// A row with its current value on the right.
    init(title: String, detail: String? = nil, systemImage: String, value: String) {
        self.init(title: title, detail: detail, systemImage: systemImage) {
            SettingsValue(text: value)
        }
    }
}

extension SettingsLine where Trailing == EmptyView {
    /// A row that is only its title, like an action.
    init(title: String, detail: String? = nil, systemImage: String, tone: Color = Theme.ink) {
        self.init(title: title, detail: detail, systemImage: systemImage, tone: tone) { EmptyView() }
    }
}
