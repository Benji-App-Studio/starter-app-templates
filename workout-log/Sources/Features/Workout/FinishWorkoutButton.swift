import SwiftUI

/// The raised arrow that ends the workout. It says what will be saved before it saves.
struct FinishWorkoutButton: View {
    let hasCheckedSets: Bool
    let message: String
    let onFinish: () -> Void
    let onDiscard: () -> Void
    @State private var asks = false

    var body: some View {
        Button { asks = true } label: {
            Image(systemName: "arrow.right")
                .font(Theme.Icon.large)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget - Theme.Size.buttonLip)
                .contentShape(.rect)
        }
        .buttonStyle(RaisedButtonStyle())
        .accessibilityLabel("Finish workout")
        .confirmationDialog(hasCheckedSets ? "Finish workout?" : "No sets checked off", isPresented: $asks, titleVisibility: .visible) {
            if hasCheckedSets {
                Button("Finish and save", action: onFinish)
            } else {
                Button("Discard workout", role: .destructive, action: onDiscard)
            }
            Button("Keep going", role: .cancel) {}
        } message: {
            Text(message)
        }
    }
}
