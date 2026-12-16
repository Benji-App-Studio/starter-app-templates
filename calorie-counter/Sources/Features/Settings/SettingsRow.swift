import SwiftUI

/// One white card in Settings: a title, an optional line under it, and a thin trailing arrow (or
/// whatever the row holds instead). Used as the label of buttons, links and menus.
struct SettingsRow: View {
    let title: String
    var subtitle: String?
    var trailing: String? = "arrow.right"
    var titleColor: Color = Theme.ink

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.Typeface.bodyBold)
                    .foregroundStyle(titleColor)
                if let subtitle {
                    Text(subtitle)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: Theme.Spacing.xs)
            if let trailing {
                Image(systemName: trailing)
                    .font(.body.weight(.light))
                    .foregroundStyle(Theme.ink)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
        .contentShape(.rect(cornerRadius: Theme.Radius.field))
    }
}
