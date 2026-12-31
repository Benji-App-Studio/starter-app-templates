import SwiftUI

/// "Here's what you can do": three benefits keyed to the goal.
struct BenefitsStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let profile = model.profile
        QuestionPage(bubble: OnboardingConfig.benefitsBubble(name: profile.displayName), pose: .cheer) {
            RackStack(spacing: Theme.Spacing.sm) {
                ForEach(OnboardingConfig.benefits[profile.goal] ?? []) { benefit in
                    HStack(spacing: Theme.Spacing.md) {
                        Image(systemName: benefit.symbol)
                            .font(Theme.Icon.large)
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.headerAvatar, height: Theme.Size.headerAvatar)
                            .background(Theme.accentTint, in: .rect(cornerRadius: Theme.Radius.table))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                            Text(benefit.title)
                                .font(Theme.Typeface.heading)
                                .foregroundStyle(Theme.ink)
                            Text(benefit.detail)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(Theme.Spacing.md)
                    .cardBackground()
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}
