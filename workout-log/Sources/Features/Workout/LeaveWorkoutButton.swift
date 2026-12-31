import SwiftUI

/// The chevron that puts the workout away: keep it for later or discard it.
struct LeaveWorkoutButton: View {
    let message: String
    let onKeep: () -> Void
    let onDiscard: () -> Void
    @State private var asks = false

    var body: some View {
        Button("Leave workout", systemImage: "chevron.down") { asks = true }
            .labelStyle(.iconOnly)
            .font(Theme.Icon.large)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .foregroundStyle(Theme.ink)
            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            .contentShape(.rect)
            .buttonStyle(PressStyle())
            .confirmationDialog("Leave this workout?", isPresented: $asks, titleVisibility: .visible) {
                Button("Keep for later", action: onKeep)
                Button("Discard workout", role: .destructive, action: onDiscard)
                Button("Keep going", role: .cancel) {}
            } message: {
                Text(message)
            }
    }
}
