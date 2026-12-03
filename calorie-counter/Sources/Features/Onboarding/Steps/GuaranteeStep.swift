import SwiftUI

/// The reassurance before the paywall. Foodvisor promises a refund; BiteCount promises what Apple
/// subscriptions actually guarantee: cancel any time.
struct GuaranteeStep: View {
    let context: QuizContext

    var body: some View {
        QuizPage(background: Theme.card, alignment: .center) {
            CancelSeal()
                .padding(.top, Theme.Spacing.xl)
            Text("Not for you? Cancel any time.")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text("Manage or cancel your subscription in two taps from your App Store settings. No forms, no hidden fees.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.body)
                .multilineTextAlignment(.center)
        } bar: {
            BottomActionBar(title: "Continue", onBack: context.back, onPrimary: context.next)
        }
    }
}
