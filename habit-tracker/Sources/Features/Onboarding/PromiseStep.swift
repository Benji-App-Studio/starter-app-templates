import SwiftUI

/// "I promise I will": five lines that check in one after another under the heart illustration.
struct PromiseStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = 0

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Image("art-promise")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.illustrationSmall, height: Theme.Size.illustrationSmall)
                    .accessibilityHidden(true)
                StepText(title: OnboardingConfig.promiseTitle)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(OnboardingConfig.promises.indices, id: \.self) { index in
                        HStack(spacing: Theme.Spacing.sm) {
                            Image(systemName: index < shown ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: Theme.Size.checkBadge))
                                .foregroundStyle(index < shown ? Theme.accent : Theme.track)
                                .accessibilityHidden(true)
                            Text(OnboardingConfig.promises[index])
                                .font(Theme.Typeface.bodyStrong)
                                .foregroundStyle(Theme.ink)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .card()
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .task {
            if reduceMotion {
                shown = OnboardingConfig.promises.count
                return
            }
            for count in 1...OnboardingConfig.promises.count {
                try? await Task.sleep(for: .milliseconds(350))
                withAnimation(Motion.quick) { shown = count }
            }
        }
        .sensoryFeedback(.selection, trigger: shown)
    }
}
