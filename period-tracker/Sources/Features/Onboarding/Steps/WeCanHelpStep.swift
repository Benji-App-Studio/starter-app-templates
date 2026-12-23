import SwiftUI

/// "We can help!": Posy cheering and three promises, then "I'm ready".
struct WeCanHelpStep: View {
    let onNext: () -> Void

    var body: some View {
        StepScaffold(primaryTitle: "I'm ready", onPrimary: onNext) {
            VStack(spacing: Theme.Spacing.xl) {
                Mascot(pose: .cheer, size: Theme.Size.heroArt)
                StepTitle(title: "We can help!")
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    BulletRow(symbol: "calendar", tint: Theme.Phase.fertile, text: "Predict your period and remind you on time.")
                    BulletRow(symbol: "pencil.and.list.clipboard", tint: Theme.accent, text: "Next, personalise your cycle calendar.")
                    BulletRow(symbol: "lock.shield", tint: Theme.Phase.luteal, text: "Your data stays on this phone. No account, no sign-up.")
                }
            }
        }
    }
}
