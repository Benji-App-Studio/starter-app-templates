import SwiftUI

/// The logo reveal: Posy and the wordmark fade up, hold, then the welcome screen follows.
struct SplashStep: View {
    let onDone: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .welcome, size: Theme.Size.smallArt * 2)
            Text(AppConfig.name)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.accent)
        }
        .opacity(shown ? 1 : 0)
        .scaleEffect(shown || reduceMotion ? 1 : 0.94)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            withAnimation(Motion.screen) { shown = true }
            try? await Task.sleep(for: Motion.splashHold)
            onDone()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(AppConfig.name)
    }
}
