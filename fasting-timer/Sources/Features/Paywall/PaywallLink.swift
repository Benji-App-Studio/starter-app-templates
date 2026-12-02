import SwiftUI

/// Restore, Terms or Privacy: small text in the 44 pt links row under the button.
struct PaywallLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.linksRow)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
