import SwiftUI

/// A text button for the secondary action under a primary one ("I slipped", "Keep counting").
struct QuietButton: View {
    let title: String
    var role: ButtonRole?
    let action: () -> Void

    var body: some View {
        Button(role: role, action: action) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(role == .destructive ? Theme.danger : Theme.secondary)
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
