import SwiftUI

struct WelcomeStep: View {
    let next: () -> Void

    private let badges = [("wifi.slash", "Works offline"), ("arrow.triangle.2.circlepath", "Spaced repetition"), ("lock", "Private")]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: Theme.Spacing.md)
            Image("art-welcome")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 280)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Remember what you learn")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Text("Flashcards that come back right before you'd forget them.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(badges, id: \.1) { badge in
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: badge.0)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                        Text(badge.1)
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .accessibilityElement(children: .combine)
                }
            }
            Spacer(minLength: Theme.Spacing.md)
            PrimaryButton(title: "Get started", action: next)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
    }
}
