import SwiftUI

/// "Welcome": Posy over two dotted waves, a serif headline, what the app does, and one button. The reference's
/// "Sign in" is left out because there are no accounts.
struct WelcomeStep: View {
    let onStart: () -> Void

    var body: some View {
        StepScaffold {
            VStack(spacing: Theme.Spacing.lg) {
                Mascot(pose: .welcome, size: Theme.Size.heroArt)
                    .frame(maxWidth: .infinity)
                    .background {
                        ZStack {
                            ForEach([0, 0.35], id: \.self) { phase in
                                DottedWave(phase: phase)
                                    .stroke(Theme.accent.opacity(0.35), style: StrokeStyle(lineWidth: Theme.Stroke.selected, lineCap: .round, dash: [0.5, 6]))
                            }
                        }
                        .frame(height: Theme.Size.smallArt)
                        .padding(.horizontal, -Theme.Spacing.gutter)
                        .accessibilityHidden(true)
                    }
                    .padding(.top, Theme.Spacing.section)
                Text("Welcome")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("Period predictions, fertile days and symptoms in one calm app. Everything stays on your phone.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Let's start", subtitle: "I'm new here", action: onStart)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.md)
                .background(Theme.background)
        }
    }
}
