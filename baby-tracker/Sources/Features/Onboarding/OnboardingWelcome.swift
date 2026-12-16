import SwiftUI

/// The first screen: the nest mark, the name and one line on what the app does.
struct OnboardingWelcome: View {
    let start: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var nameSize: CGFloat = 46
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: Theme.Spacing.sm) {
                Image("art-mark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 132, height: 132)
                    .accessibilityHidden(true)
                    .opacity(appeared ? 1 : 0)
                    .scaleEffect(appeared || reduceMotion ? 1 : 0.94)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(AppConfig.name)
                        .font(.system(size: nameSize, weight: .regular, design: .serif))
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("A calm tracker for baby and you")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared || reduceMotion ? 0 : 12)
            }
            Spacer()
            PrimaryButton(title: "Get Started", action: start)
            Text("Everything you log stays on this iPhone.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .frame(minHeight: Theme.Size.minTap)
                .padding(.top, Theme.Spacing.sm)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
        .onAppear { withAnimation(Motion.screen) { appeared = true } }
    }
}
