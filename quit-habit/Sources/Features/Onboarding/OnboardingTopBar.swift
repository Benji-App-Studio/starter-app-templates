import SwiftUI

/// On quiz pages, a thin rounded progress bar at the top, inset to the page gutter like the content
/// under it; under it a quiet "Back".
struct OnboardingTopBar: View {
    let flow: OnboardingFlow

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ProgressBar(value: flow.step.showsProgress ? flow.progress : 0, height: Theme.Size.topBar)
                .opacity(flow.step.showsProgress ? 1 : 0)
                .accessibilityLabel("Questionnaire progress")
                .accessibilityHidden(!flow.step.showsProgress)
                .padding(.horizontal, Theme.Spacing.gutter)
            if flow.step.allowsBack, flow.path.count > 1 {
                Button("Back", action: flow.back)
                    .font(Theme.Typeface.quiet)
                    .foregroundStyle(Theme.secondary)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget, alignment: .leading)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
                    .padding(.horizontal, Theme.Spacing.gutter)
            } else {
                Color.clear.frame(height: Theme.Size.tapTarget)
            }
        }
        .animation(Motion.quick, value: flow.step.showsProgress)
    }
}
