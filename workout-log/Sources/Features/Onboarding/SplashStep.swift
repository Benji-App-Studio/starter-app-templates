import SwiftUI

/// "Welcome to Setlog" on the full accent colour, moving on by itself.
struct SplashStep: View {
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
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
