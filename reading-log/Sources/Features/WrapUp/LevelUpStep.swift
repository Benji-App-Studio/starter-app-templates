import SwiftUI

/// "Level up!": the new level in a gold star and the hours read so far, on the accent colour.
struct LevelUpStep: View {
    let level: Int
    let totalSeconds: Int
    let onNext: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            Text("LEVEL UP!")
                .font(Theme.Typeface.display)
                .kerning(1.5)
                .foregroundStyle(Theme.onAccent)
                .accessibilityAddTraits(.isHeader)
            ZStack {
                Circle()
                    .fill(Theme.onAccent.opacity(0.14))
                    .frame(width: Theme.Size.ring, height: Theme.Size.ring)
                Image(art: .star)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.stepArt, height: Theme.Size.stepArt)
                Text("\(level)")
                    .font(Theme.Typeface.bigNumber)
                    .monospacedDigit()
                    .foregroundStyle(Theme.onGold)
                    // The star's body sits a little under the picture's centre (measured on the
                    // art: about 54% down, below the ribbon).
                    .offset(y: Theme.Spacing.xs)
            }
            .scaleEffect(shown || reduceMotion ? 1 : 0.6)
            .opacity(shown ? 1 : 0)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Level \(level)")
            VStack(spacing: Theme.Spacing.xs) {
                Text("Total hours read:")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.onAccent)
                Label("\(totalSeconds / 3600)", systemImage: "clock.fill")
                    .font(Theme.Typeface.stat)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(minHeight: Theme.Size.primaryButton)
                    .background(Theme.surface, in: .capsule)
            }
            Spacer()
            PrimaryButton(title: "Continue", fill: Theme.surface, ink: Theme.ink, action: onNext)
                .padding(.bottom, Theme.Spacing.sm)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.accent.ignoresSafeArea())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.success, trigger: shown) { _, new in new }
        .onAppear {
            withAnimation(Motion.screen) { shown = true }
        }
    }
}
