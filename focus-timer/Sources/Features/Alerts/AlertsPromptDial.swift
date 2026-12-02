import SwiftUI

/// The pre-prompt's one drawn object: the dial at your length with a bell on its cap, the timer
/// that will ring. Decorative; the text beside it says everything.
struct AlertsPromptDial: View {
    let minutes: Int

    var body: some View {
        DialView(minutes: Double(minutes)) {
            Image(systemName: "bell.fill")
                .font(Theme.Typeface.numeral)
                .foregroundStyle(Theme.accent)
        }
        .frame(width: Theme.Size.paywallDial, height: Theme.Size.paywallDial)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}
