import SwiftUI

/// "Welcome to Setlog" on the full accent colour: the panel comes down over the page, stays a moment
/// and goes up again by itself.
struct SplashStep: View {
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Mascot(pose: .cheer, size: Theme.Size.mascotLarge)
            Text(OnboardingConfig.splashLead)
                .font(Theme.Typeface.title)
            Text(AppConfig.name.uppercased())
                .font(Theme.Typeface.splash)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.number)
        }
        .foregroundStyle(Theme.onAccent)
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.accent.ignoresSafeArea())
        .lowered()
        .accessibilityElement(children: .combine)
        .task {
            do {
                try await Task.sleep(for: Motion.autoAdvance)
            } catch {
                return
            }
            onDone()
        }
    }
}
