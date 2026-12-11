import SwiftUI

/// A quiet secondary action under a primary button ("View all plans", "Maybe later").
struct TextLinkButton: View {
    let title: String
    var role: ButtonRole?
    let action: () -> Void

    var body: some View {
        Button(role: role, action: action) {
            Text(title)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(role == .destructive ? Theme.danger : Theme.accent)
                .multilineTextAlignment(.center)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
