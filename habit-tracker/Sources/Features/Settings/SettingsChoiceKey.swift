import SwiftUI

/// A key for a Settings choice (check-in time, theme): a symbol, the label and an optional value.
/// The chosen key fills with the accent, like an answer in onboarding.
struct SettingsChoiceKey: View {
    let label: String
    var detail: String?
    let symbol: String
    let isSelected: Bool
    /// Symbol above the label (the narrow theme keys) instead of beside it.
    var isStacked = false
    let action: () -> Void

    var body: some View {
        let layout = isStacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        Button(action: action) {
            layout {
                Image(systemName: symbol)
                    .font(.title3)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.accent)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(label)
                        .font(Theme.Typeface.label)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    if let detail {
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(isSelected ? Theme.onAccentSecondary : Theme.secondary)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.settingsKey, alignment: .leading)
        }
        .buttonStyle(KeyButtonStyle(isSelected: isSelected))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
