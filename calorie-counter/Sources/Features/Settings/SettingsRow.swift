import SwiftUI

/// One tappable Settings line: a symbol in a fixed column, the title, an optional symbol on the
/// right (an arrow for links that leave the app), and a hairline under it.
struct SettingsRow: View {
    let title: String
    let systemImage: String
    var trailingImage: String?
    var isDestructive = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SettingsLine(systemImage: systemImage, isDestructive: isDestructive) {
                Text(title)
            } trailing: {
                if let trailingImage {
                    Image(systemName: trailingImage)
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(RowPressStyle())
    }
}
