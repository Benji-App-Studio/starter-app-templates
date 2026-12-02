import SwiftUI

/// A settings row title with one line of detail under it.
struct SettingsLabel: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
            Text(detail)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
    }
}
