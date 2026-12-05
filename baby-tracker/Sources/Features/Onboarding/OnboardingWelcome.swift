import SwiftUI

/// The first screen: the nest mark, the name and one line on what the app does.
struct OnboardingWelcome: View {
    let start: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()
            Image("art-mark")
                .resizable()
                .scaledToFit()
                .frame(width: 180, height: 180)
                .accessibilityHidden(true)
                .opacity(appeared ? 1 : 0)
                .scaleEffect(appeared || reduceMotion ? 1 : 0.94)
            VStack(spacing: Theme.Spacing.xs) {
                Text(AppConfig.name)
                    .font(.system(size: 44, weight: .semibold, design: .serif))
                    .foregroundStyle(Theme.ink)
                Text("Feeds, sleep and diapers in one calm place, for the long days and the longer nights.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared || reduceMotion ? 0 : 12)
            Spacer()
            PrimaryButton(title: "Get Started", action: start)
            Text("Everything you log stays on this iPhone.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
        .onAppear { withAnimation(Motion.screen) { appeared = true } }
    }
}
