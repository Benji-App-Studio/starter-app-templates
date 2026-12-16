import SwiftUI

struct HabitsIntroStep: View {
    let next: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            CenteredScroll(spacing: Theme.Spacing.md) {
                Spacer(minLength: 0)
                Image("art-cap")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 96, height: 96)
                    .background { SoftGlow(size: 220) }
                    .accessibilityHidden(true)
                Text("A few quick questions about your memory habits")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.md)
                Spacer(minLength: 0)
            }
            PrimaryButton(title: "Continue", action: next)
                .padding(.horizontal, Theme.Spacing.gutter)
        }
        .padding(.bottom, Theme.Spacing.md)
    }
}
