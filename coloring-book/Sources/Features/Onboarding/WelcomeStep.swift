import SwiftUI

/// The first page: a painted mandala rising behind the mark, the name, and what comes next.
struct WelcomeStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var turned = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            // Only the lower part of the mandala shows, like a sun coming over the top edge.
            Color.clear
                .frame(height: 170)
                .overlay(alignment: .bottom) {
                    Image(decorative: "cover-mandalas")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 340, height: 340)
                        .clipShape(.circle)
                        .overlay { Circle().strokeBorder(Theme.paperInk, lineWidth: 3) }
                        .rotationEffect(.degrees(turned ? 0 : -Motion.arriveTurn))
                }
                .accessibilityHidden(true)

            VStack(spacing: Theme.Spacing.xs) {
                BloomMark(size: 60)
                Text(AppConfig.name.lowercased())
                    .font(.system(size: 40, weight: .light, design: .rounded))
                    .foregroundStyle(Theme.ink)
                Text(OnboardingConfig.tagline)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .accessibilityElement(children: .combine)

            Spacer(minLength: 0)
            Text(OnboardingConfig.welcomeTitle)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Text(OnboardingConfig.welcomeBody)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.Spacing.xl)
        .onAppear {
            guard !reduceMotion else {
                turned = true
                return
            }
            withAnimation(Motion.arrive) { turned = true }
        }
    }
}
