import SwiftUI

/// "Welcome to Pro" with Kip cheering in a white disc. Moves on by itself after `Motion.autoAdvance`.
struct ProCelebration: View {
    let onFinish: () -> Void

    var body: some View {
        CenteredScrollPage {
            VStack(spacing: Theme.Spacing.section) {
                Text("Welcome to Pro!".uppercased())
                    .font(Theme.Typeface.splash)
                    .foregroundStyle(Theme.onHero)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(Theme.Fit.label)
                    .accessibilityAddTraits(.isHeader)
                Circle()
                    .fill(Theme.onHero)
                    .frame(width: Theme.Size.proMedallion, height: Theme.Size.proMedallion)
                    .overlay { Mascot(pose: .cheer, size: Theme.Size.proMedallionMascot, breathes: true) }
            }
        }
        .task {
            try? await Task.sleep(for: Motion.autoAdvance)
            guard !Task.isCancelled else { return }
            onFinish()
        }
    }
}
