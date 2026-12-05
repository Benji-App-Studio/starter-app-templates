import SwiftUI

/// Shown once, over the first saved entry: the local free trial has begun.
struct TrialStartedSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ArtIcon(name: "art-mark", size: 96)
                .scaleEffect(appeared || reduceMotion ? 1 : 0.85)
                .opacity(appeared ? 1 : 0)
            Text(TrialConfig.startedTitle)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(TrialConfig.startedMessage)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            PrimaryButton(title: "Got it") { dismiss() }
        }
        .padding(Theme.Spacing.xl)
        .presentationDetents([.medium])
        .presentationBackground(Theme.background)
        .sensoryFeedback(.success, trigger: appeared)
        .onAppear { withAnimation(Motion.step) { appeared = true } }
    }
}
