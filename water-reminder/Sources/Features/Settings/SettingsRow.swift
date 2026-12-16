import SwiftUI

/// One settings row on the page: a symbol on a soft tile in its colour, the title (and a line under it), and
/// whatever sits on the right: a value, a menu, a mark. The title stays on one line with the right
/// side until accessibility text sizes, where the right side moves under it.
struct SettingsRow<Trailing: View>: View {
    let title: String
    let systemImage: String
    var subtitle: String?
    var tint: Color = Theme.accent
    var isDestructive = false
    /// True when the control on the right already says the title to VoiceOver (a menu picker), so
    /// it is not heard twice.
    var controlSaysTitle = false
    @ViewBuilder let trailing: Trailing

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: systemImage)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(iconTint)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .frame(width: Theme.Size.rowIcon, height: Theme.Size.rowIcon)
                .background(iconTint.opacity(0.14), in: .rect(cornerRadius: Theme.Radius.rowIcon))
                .accessibilityHidden(true)
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
            layout {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.body.weight(.semibold))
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
        .frame(minHeight: Theme.Size.settingsRow)
        .contentShape(.rect)
    }

    private var iconTint: Color { isDestructive ? Theme.destructive : tint }
}

extension SettingsRow where Trailing == EmptyView {
    init(title: String, systemImage: String, subtitle: String? = nil, tint: Color = Theme.accent, isDestructive: Bool = false) {
        self.init(title: title, systemImage: systemImage, subtitle: subtitle, tint: tint, isDestructive: isDestructive) {
            EmptyView()
        }
    }
}
