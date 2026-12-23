import SwiftUI

/// "I promise I will": a sparkle title, five lines that seal one after another, and the heart
/// illustration resting at the bottom above the button.
struct PromiseStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            HStack(spacing: Theme.Spacing.xs) {
                Image("sparkle").resizable().scaledToFit()
                    .frame(width: Theme.Size.checkBadge + Theme.Spacing.sm, height: Theme.Size.checkBadge + Theme.Spacing.sm)
                    .accessibilityHidden(true)
                Text(OnboardingConfig.promiseTitle)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ForEach(OnboardingConfig.promises.indices, id: \.self) { index in
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: index < shown ? "checkmark.seal.fill" : "seal")
                            .font(.system(size: Theme.Size.checkBadge + Theme.Spacing.xxs))
                            .foregroundStyle(index < shown ? Theme.success : Theme.track)
                            .contentTransition(.symbolEffect(.replace))
                            .accessibilityHidden(true)
                        Text(OnboardingConfig.promises[index])
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Spacer(minLength: 0)
            Image("art-promise")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: Theme.Size.illustration)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.xl)
        .padding(.top, Theme.Spacing.lg)
        .task {
            if reduceMotion {
                shown = OnboardingConfig.promises.count
                return
            }
            for count in 1...OnboardingConfig.promises.count {
                try? await Task.sleep(for: Motion.staggerInterval)
                withAnimation(Motion.quick) { shown = count }
            }
        }
    }
}
