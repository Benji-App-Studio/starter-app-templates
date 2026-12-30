import SwiftUI

/// On quiz pages, a thin rounded progress bar at the top, inset to the page gutter like the content
/// under it; under it a round Back button.
struct OnboardingTopBar: View {
    let flow: OnboardingFlow

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ProgressBar(value: flow.step.showsProgress ? flow.progress : 0, height: Theme.Size.topBar)
                .opacity(flow.step.showsProgress ? 1 : 0)
                .accessibilityLabel("Questionnaire progress")
                .accessibilityHidden(!flow.step.showsProgress)
                .padding(.horizontal, Theme.Spacing.gutter)
            if flow.path.count > 1 {
                IconButton(title: "Back", systemImage: "chevron.left", tint: Theme.ink, action: flow.back)
                    .background(Theme.onSky, in: .circle)
                    .padding(.horizontal, Theme.Spacing.gutter)
            } else {
                Color.clear.frame(height: Theme.Size.tapTarget)
            }
        }
        .animation(Motion.quick, value: flow.step.showsProgress)
    }
}
