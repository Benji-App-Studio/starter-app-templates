import SwiftUI

/// The round rose + that adds a transaction, floating above the content.
struct AddButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .regular))
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.fab, height: Theme.Size.fab)
                .background(Theme.accent, in: .circle)
                .shadow(color: Theme.accent.opacity(0.35), radius: 10, y: 4)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Add transaction")
    }
}
