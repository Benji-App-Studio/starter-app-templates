import SwiftUI

/// Said once, after the first saved entry: the free trial has begun. The nest it was woven into turns up
/// round the news.
struct TrialStartedSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var woven = 0.0

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                NestDial(woven: woven)
                    .background { NestBowl(scene: .awake).scaleEffect(NestDial.bowl + 0.03) }
                    .frame(height: 168)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(TrialConfig.startedTitle)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(TrialConfig.startedMessage)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
            }
            .padding(Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Got it") { dismiss() }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
        }
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(440), .large])
        .onAppear { withAnimation(Motion.reduced(Motion.nest, reduceMotion: reduceMotion)) { woven = 1 } }
    }
}
