import SwiftUI

/// START on the bread board and a small BACK, under the timer device.
struct SetupButtons: View {
    let onStart: () -> Void
    let onBack: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            FocusBoardButton(title: "START", action: onStart)
            Button("BACK", action: onBack)
                .buttonStyle(.compact(.coral, height: Theme.Size.smallButton, minWidth: Theme.Size.hit * 2))
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
