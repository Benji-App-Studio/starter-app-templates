import SwiftUI

/// One settings row on the page: a symbol in a fixed column, the title (and a line under it), and
/// whatever sits on the right: a value, a menu, a mark. The title stays on one line with the right
/// side until accessibility text sizes, where the right side moves under it.
struct SettingsRow<Trailing: View>: View {
    let title: String
    let systemImage: String
    var subtitle: String?
    var isDestructive = false
    /// True when the control on the right already says the title to VoiceOver (a menu picker), so
    /// it is not heard twice.
    var controlSaysTitle = false
    @ViewBuilder let trailing: Trailing

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: systemImage)
                .font(Theme.Typeface.body)
                .foregroundStyle(isDestructive ? Theme.destructive : Theme.secondary)
                .frame(width: Theme.Size.symbolColumn)
                .accessibilityHidden(true)
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
            layout {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(isDestructive ? Theme.destructive : Theme.ink)
                    if let subtitle {
                        Text(subtitle)
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .accessibilityHidden(controlSaysTitle)
                if !dynamicTypeSize.isAccessibilitySize {
                    Spacer(minLength: Theme.Spacing.xs)
                }
                trailing
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
    }
}

extension SettingsRow where Trailing == EmptyView {
    init(title: String, systemImage: String, subtitle: String? = nil, isDestructive: Bool = false) {
        self.init(title: title, systemImage: systemImage, subtitle: subtitle, isDestructive: isDestructive) {
            EmptyView()
        }
    }
}
