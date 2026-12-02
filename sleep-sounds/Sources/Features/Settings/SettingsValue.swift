import SwiftUI

/// A setting's current value on the right of its row, rolling when it changes.
struct SettingsValue: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.callout)
            .monospacedDigit()
            .foregroundStyle(Theme.muted)
            .multilineTextAlignment(.trailing)
            .contentTransition(.numericText())
    }
}
