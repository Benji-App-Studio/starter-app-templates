import SwiftUI

/// A row that does something: a sign and a title.
struct SettingsRow: View {
    let title: String
    let symbol: String
    var color = Theme.ink
    let action: () -> Void
    /// The column of signs grows with the text.
    @ScaledMetric(relativeTo: .body) private var signWidth = 26.0

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol).frame(width: signWidth)
                Text(title).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .foregroundStyle(color)
            .frame(minHeight: Theme.Size.tap)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.99))
    }
}
