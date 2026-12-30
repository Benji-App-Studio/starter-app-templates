import SwiftUI

/// The round + in the middle of the tab bar.
struct PlusButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.plusButton, height: Theme.Size.plusButton)
                .background(Theme.accent, in: .circle)
                .contentShape(.circle)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Log something")
    }
}
