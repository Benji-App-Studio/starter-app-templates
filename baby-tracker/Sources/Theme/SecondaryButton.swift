import SwiftUI

/// The outlined pill that sits under or beside a primary button.
struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.body.weight(.medium))
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.primaryButton)
                .foregroundStyle(Theme.ink)
                .overlay { Capsule().strokeBorder(Theme.ink.opacity(0.85), lineWidth: 1) }
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
    }
}
