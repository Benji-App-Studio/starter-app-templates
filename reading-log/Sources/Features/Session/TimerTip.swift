import SwiftUI

/// The one-time tip on the timer: what the page number at the top is for.
struct TimerTip: View {
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: Theme.Spacing.md) {
                Image(systemName: "hand.tap.fill")
                    .font(.largeTitle)
                    .foregroundStyle(Theme.accent)
                Text("Tap the page number at the top to change the page this session starts from.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                PrimaryButton(title: "Got it", action: onClose)
            }
            .padding(Theme.Spacing.xl)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .padding(.horizontal, Theme.Spacing.section)
        }
        .accessibilityAddTraits(.isModal)
    }
}
