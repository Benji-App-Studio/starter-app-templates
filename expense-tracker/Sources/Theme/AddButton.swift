import SwiftUI

/// The rose + that adds a transaction: a watercolour blot rather than a glossy circle.
struct AddButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .regular))
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.fab, height: Theme.Size.fab)
                .background {
                    Image(decorative: "WashBlot")
                        .resizable()
                        .scaledToFit()
                        .scaleEffect(1.18)
                        .foregroundStyle(Theme.accent)
                        .background(Theme.accent.opacity(0.92), in: .circle)
                }
                .shadow(color: Theme.accent.opacity(0.22), radius: 8, y: 3)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Add transaction")
    }
}
