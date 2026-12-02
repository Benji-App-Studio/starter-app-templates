import SwiftUI

/// The secondary action that sits beside a primary one: text only, full tap height, so it recedes.
struct QuietButton: View {
    let title: String
    var role: ButtonRole?
    let action: () -> Void

    var body: some View {
        Button(title, role: role, action: action)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.secondary)
            .frame(minWidth: Theme.Size.hit * 2, minHeight: Theme.Size.primaryButton)
            .contentShape(.rect)
            .buttonStyle(PressStyle())
    }
}
