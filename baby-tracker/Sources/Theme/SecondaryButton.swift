import SwiftUI

/// The outlined pill that sits under or beside a primary button.
struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.primaryButton)
                .foregroundStyle(Theme.ink)
                .overlay { Capsule().strokeBorder(Theme.ink.opacity(0.7), lineWidth: 1.5) }
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
    }
}
