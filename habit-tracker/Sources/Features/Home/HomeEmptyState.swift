import SwiftUI

/// The rocket in a pink circle, a title and a hint. On first run a bubble points down at +.
struct HomeEmptyState: View {
    let title: String
    let message: String
    let showsTip: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathing = false

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Spacer(minLength: Theme.Spacing.xl)
            Image("art-rocket")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.illustrationSmall, height: Theme.Size.illustrationSmall)
                .padding(Theme.Spacing.lg)
                .background(Theme.wash, in: .circle)
                // The rocket breathes slowly while the screen waits; it stays still with Reduce Motion.
                .scaleEffect(breathing ? Motion.breatheScale : 1)
                .animation(Motion.unlessReduced(Motion.breathe, reduceMotion), value: breathing)
                .onAppear { breathing = !reduceMotion }
                .onChange(of: reduceMotion) { _, reduced in breathing = !reduced }
                .accessibilityHidden(true)
            Text(title)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            Text(message)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            Spacer(minLength: Theme.Spacing.xl)
            if showsTip {
                HomeTip()
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
