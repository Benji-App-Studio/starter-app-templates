import SwiftUI

/// The first words of the app. There is no "Log in", because Lithe has no accounts.
struct WelcomePanel: View {
    let onStart: () -> Void

    var body: some View {
        PanelLayout(spacing: Theme.Spacing.xs) {
            WrittenText(text: "Stretch a little,\nfeel a lot better", delay: 0.3)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text("Short classes with Noa, made to fit your body and your day.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .risesIn(4)
        } buttons: {
            PrimaryButton(title: "Start", action: onStart)
                .risesIn(7)
        }
    }
}
