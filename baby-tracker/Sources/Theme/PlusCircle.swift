import SwiftUI

/// The round "+" on every card header. Locked (after the trial) it shows a small lock instead.
struct PlusCircle: View {
    var locked = false
    let label: String
    let action: () -> Void
    @State private var lockedTaps = 0

    var body: some View {
        Button {
            if locked { lockedTaps += 1 }
            action()
        } label: {
            Image(systemName: locked ? "lock.fill" : "plus")
                .font(.system(size: locked ? 13 : 16, weight: .bold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.plusButton, height: Theme.Size.plusButton)
                .background(Theme.accent, in: .circle)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .sensoryFeedback(.warning, trigger: lockedTaps)
        .accessibilityLabel(locked ? "\(label), needs a subscription" : label)
    }
}
