import SwiftUI

/// A row's symbol in a fixed column, so every title in Settings starts on the same line.
struct SettingsIcon: View {
    let symbol: String
    var tint: Color = Theme.muted

    var body: some View {
        Image(systemName: symbol)
            .font(Theme.Typeface.callout)
            .foregroundStyle(tint)
            .frame(width: Theme.Size.iconColumn, alignment: .leading)
            .accessibilityHidden(true)
    }
}
