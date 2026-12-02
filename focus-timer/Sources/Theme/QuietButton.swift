import SwiftUI

/// The secondary action that sits beside a primary one: text only, full tap height, so it recedes.
struct QuietButton: View {
    let title: String
    var role: ButtonRole?
    let action: () -> Void

    var body: some View {
        Button(role: role, action: action) {
            Text(title)
                .font(Theme.Typeface.headline)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Typeface.buttonScale)
                .foregroundStyle(Theme.secondary)
                // The target is on the label, so the whole button height takes the tap.
                .frame(minWidth: Theme.Size.hit * 2, minHeight: Theme.Size.primaryButton)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
