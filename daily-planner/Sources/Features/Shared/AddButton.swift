import SwiftUI

/// The round "+" in the app color.
struct AddButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.fab, height: Theme.Size.fab)
                .background(.tint, in: .circle)
                .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
        }
        .buttonStyle(PressStyle(scale: 0.92))
        .accessibilityLabel("Add task")
    }
}
