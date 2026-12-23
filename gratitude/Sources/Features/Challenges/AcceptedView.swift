import SwiftUI

/// "You are awesome!" right after accepting a challenge.
struct AcceptedView: View {
    let challenge: Challenge
    let start: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: Theme.Spacing.md)
            ArtImage("art-star")
                .frame(maxHeight: 200)
                .scaleEffect(isShown || reduceMotion ? 1 : 0.9)
                .opacity(isShown ? 1 : 0)
            VStack(spacing: Theme.Spacing.xs) {
                Text("You are awesome!")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("You accepted \(challenge.title). One small day at a time: a new day unlocks each morning.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: Theme.Spacing.md)
            PrimaryButton(title: "Start Day 1", action: start)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Backdrop())
        .presentationDetents([.large])
        .sensoryFeedback(.success, trigger: isShown)
        .onAppear { withAnimation(Motion.screen) { isShown = true } }
    }
}
