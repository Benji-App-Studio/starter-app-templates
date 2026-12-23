import SwiftUI

/// The logo reveal: Posy and the wordmark fade up, hold and fade out, then the welcome screen
/// fades in on a clear screen.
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
            // Fade the logo out first so it never sits over the welcome screen as that fades in.
            withAnimation(Motion.screen) { shown = false }
            try? await Task.sleep(for: Motion.splashFade)
            onDone()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(AppConfig.name)
    }
}
