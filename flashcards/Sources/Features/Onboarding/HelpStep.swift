import SwiftUI

struct HelpStep: View {
    let next: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            CenteredScroll(spacing: Theme.Spacing.lg) {
                Spacer(minLength: 0)
                VStack(spacing: Theme.Spacing.sm) {
                    Text("\(AppConfig.name) is here to help!")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text("Turn a textbook, a lecture or a word you heard today into cards that come back right on time.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                Image("art-help")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .frame(height: 240)
                    .background { SoftGlow(size: 300) }
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
            }
            PrimaryButton(title: "Continue", action: next)
                .padding(.horizontal, Theme.Spacing.gutter)
        }
        .padding(.bottom, Theme.Spacing.md)
    }
}
