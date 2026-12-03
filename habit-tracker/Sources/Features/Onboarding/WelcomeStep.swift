import SwiftUI

/// The welcome: the illustration between laurels, a scatter of confetti dots, title and line.
struct WelcomeStep: View {
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Image("art-welcome")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: Theme.Size.illustration, maxHeight: Theme.Size.illustration)
                    .background(alignment: .center) { confetti }
                    .accessibilityHidden(true)
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: "laurel.leading").accessibilityHidden(true)
                    Text("Your daily habit companion")
                        .font(Theme.Typeface.captionStrong)
                    Image(systemName: "laurel.trailing").accessibilityHidden(true)
                }
                .font(.system(size: Theme.Size.laurel))
                .foregroundStyle(Theme.gold)
                StepText(title: OnboardingConfig.welcomeTitle, message: OnboardingConfig.welcomeMessage)
            }
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var confetti: some View {
        let dots: [(CGFloat, CGFloat, HabitColor)] = [
            (-120, -90, .butter), (110, -100, .sky), (-130, 40, .mint), (125, 30, .rose),
            (-80, 110, .lavender), (90, 115, .peach), (0, -125, .coral), (-20, 125, .teal),
        ]
        return ZStack {
            ForEach(dots.indices, id: \.self) { index in
                Circle()
                    .fill(dots[index].2.fill)
                    .frame(width: Theme.Spacing.sm, height: Theme.Spacing.sm)
                    .offset(x: dots[index].0, y: dots[index].1)
            }
        }
    }
}
