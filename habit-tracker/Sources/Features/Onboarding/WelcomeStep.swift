import SwiftUI

/// The welcome: three gold-laurel promises, the illustration in a scatter of confetti dots, then the
/// title and line on a white panel rising from the bottom.
struct WelcomeStep: View {
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: Theme.Spacing.md) {
                ForEach(OnboardingConfig.welcomeBadges, id: \.title) { badge in
                    laurel(badge.title, badge.line)
                }
            }
            .padding(.top, Theme.Spacing.lg)
            Spacer(minLength: Theme.Spacing.md)
            Image("art-welcome")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.illustration, maxHeight: Theme.Size.illustration)
                .background(alignment: .center) { confetti }
                .accessibilityHidden(true)
            Spacer(minLength: Theme.Spacing.md)
            StepText(title: OnboardingConfig.welcomeTitle, message: OnboardingConfig.welcomeMessage)
                .padding(.vertical, Theme.Spacing.xl)
                .frame(maxWidth: .infinity)
                // Only the white runs on under the pinned button; the text stays clear of it.
                .background {
                    UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet)
                        .fill(Theme.surface)
                        .ignoresSafeArea(edges: .bottom)
                }
        }
    }

    /// A short claim between two gold laurels: bold line on top, small line under it.
    private func laurel(_ title: String, _ line: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "laurel.leading")
            VStack(spacing: 2) {
                Text(title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text(line)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .frame(minWidth: Theme.Size.laurelText)
            Image(systemName: "laurel.trailing")
        }
        .font(.system(size: Theme.Size.laurel + Theme.Spacing.xs, weight: .light))
        .foregroundStyle(Theme.gold)
        .accessibilityElement(children: .combine)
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
