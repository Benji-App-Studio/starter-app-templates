import SwiftUI

/// One line of a benefits list: a small seal and the text.
struct CheckLine: View {
    let text: String

    var body: some View {
        Label {
            Text(text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "checkmark.seal.fill")
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
        }
    }
}
