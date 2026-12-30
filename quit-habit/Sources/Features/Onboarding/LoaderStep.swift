import SwiftUI

/// "Customizing your plan..." in Nimbus's bubble while the bar fills, then it moves on by itself.
struct LoaderStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onDone: () -> Void
    @State private var filled = false
    @State private var done = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: Theme.Spacing.md)
            ChatBubble(line: ChatLine(speaker: .nimbus, title: "Customizing your plan...", text: "Based on what you've shared today, we're confident we've put together **a great program for you!**"))
                .padding(.horizontal, Theme.Spacing.gutter)
                .gust()
            Art.nimbusClipboard.image
                .resizable()
                .scaledToFit()
                .frame(maxHeight: Theme.Size.hero)
                .accessibilityHidden(true)
                .gust(1)
            ProgressBar(value: filled ? 1 : 0.05)
                .animation(reduceMotion ? nil : Motion.loaderFill, value: filled)
                .padding(.horizontal, Theme.Spacing.section * 2)
                .padding(.bottom, Theme.Spacing.section)
                .accessibilityLabel("Building your plan")
                .gust(2)
        }
        .sensoryFeedback(.success, trigger: done)
        .task {
            filled = true
            try? await Task.sleep(for: Motion.loaderDuration)
            done = true
            onDone()
        }
    }
}
