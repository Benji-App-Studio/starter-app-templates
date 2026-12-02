import SwiftUI

/// One line of the settings page: the symbol and title on the left, an optional value or control
/// in the right-hand column, a rule under it. Wrap it in a Button for an action row.
struct SettingsRow<Trailing: View>: View {
    let title: String
    let symbol: String
    var detail: String?
    var isDestructive = false
    /// False when the trailing control (a menu picker) already says the title to VoiceOver.
    var speaksTitle = true
    @ViewBuilder let trailing: Trailing

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.hairline) {
                    SettingsLabel(title: title, symbol: symbol, isDestructive: isDestructive)
                    if let detail {
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .padding(.leading, Theme.Size.leadingColumn + Theme.Spacing.sm)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityHidden(!speaksTitle)
                trailing
            }
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
            Rule()
        }
    }
}

extension SettingsRow where Trailing == EmptyView {
    init(title: String, symbol: String, detail: String? = nil, isDestructive: Bool = false) {
        self.init(title: title, symbol: symbol, detail: detail, isDestructive: isDestructive) { EmptyView() }
    }
}
