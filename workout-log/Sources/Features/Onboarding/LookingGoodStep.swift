import SwiftUI

/// "Looking good": the picked avatar on rays under a big title.
struct LookingGoodStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                Text(OnboardingConfig.lookingGood)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(OnboardingConfig.lookingGoodDetail)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                AvatarHero(avatar: model.profile.avatar)
                    .padding(.top, Theme.Spacing.lg)
            }
            .multilineTextAlignment(.center)
            .padding(Theme.Spacing.gutter)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollIndicators(.hidden)
    }
}
