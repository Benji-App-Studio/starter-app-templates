import SwiftUI

/// A small text link under the paywall button, with a full-height tap area.
struct FooterLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.onSkySecondary)
                .contentTransition(.opacity)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
