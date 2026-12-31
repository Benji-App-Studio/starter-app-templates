import SwiftUI

/// The short letter at the end of onboarding, and how to read the nest.
struct WelcomeNote: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("This nest is your baby's day. Everything you log is woven in at its hour.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            NestKey()
            Text(model.entitled ? "Everything you write stays on this iPhone."
                                : "Your first week is free, and everything you write stays on this iPhone.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
    }
}
