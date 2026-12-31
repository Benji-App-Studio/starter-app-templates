import SwiftUI

/// "Looking good": the picked avatar on rays under a big title.
struct LookingGoodStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        FilledPage {
            RackStack(alignment: .center, spacing: Theme.Spacing.lg, from: 0) {
                VStack(spacing: Theme.Spacing.xs) {
                    Text(OnboardingConfig.lookingGood)
                        .font(Theme.Typeface.masthead)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(OnboardingConfig.lookingGoodDetail)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.center)
                AvatarHero(avatar: model.profile.avatar)
            }
        }
    }
}
