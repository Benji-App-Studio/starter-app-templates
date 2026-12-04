import SwiftUI

/// The paywall's X. It fades in after `Motion.closeDelay`, as the reference does, and cannot be
/// tapped or reached by VoiceOver until it shows.
struct PaywallCloseButton: View {
    let action: () -> Void
    @State private var isShown = false

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(Theme.Icon.bar)
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Close")
        .opacity(isShown ? 1 : 0)
        .allowsHitTesting(isShown)
        .accessibilityHidden(!isShown)
        .task {
            try? await Task.sleep(for: Motion.closeDelay)
            withAnimation(Motion.step) { isShown = true }
        }
    }
}
