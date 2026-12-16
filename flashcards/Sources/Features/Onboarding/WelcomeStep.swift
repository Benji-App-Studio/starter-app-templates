import SwiftUI

struct WelcomeStep: View {
    let next: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            CenteredScroll(spacing: Theme.Spacing.lg) {
                Image("art-welcome")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 300)
                    .background { SoftGlow(size: 320) }
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
                VStack(spacing: Theme.Spacing.sm) {
                    Image("art-mark")
                        .resizable()
                        .scaledToFit()
                        .padding(6)
                        .frame(width: 56, height: 56)
                        .background(Theme.surface, in: .rect(cornerRadius: 16))
                        .shadow(color: Theme.accent.opacity(0.18), radius: 10, y: 4)
                        .accessibilityHidden(true)
                    Text("Remember what you learn with \(AppConfig.name) flashcards")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                }
                VStack(spacing: Theme.Spacing.xs) {
                    HStack(spacing: Theme.Spacing.lg) {
                        LaurelBadge(title: "Works offline", detail: "everywhere")
                        LaurelBadge(title: "No account", detail: "needed")
                    }
                    LaurelBadge(title: "Spaced repetition", detail: "built in")
                }
                Spacer(minLength: 0)
            }
            PrimaryButton(title: "Get started", action: next)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.md)
    }
}
