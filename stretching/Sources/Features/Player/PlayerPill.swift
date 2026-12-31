import SwiftUI

/// The one wide button under the clock of a class.
struct PlayerPill: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.Player.ink)
                .contentTransition(.opacity)
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(Theme.Player.control, in: .capsule)
        }
        .buttonStyle(PressStyle())
    }
}
