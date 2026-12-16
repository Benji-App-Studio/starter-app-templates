import SwiftUI

/// "We know that quitting smoking can seem daunting." — a card for each fear picked, up to three.
struct ReassuranceStep: View {
    let fears: [Fear]
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Text("We know that quitting smoking can seem daunting.")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.accentInk)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.md)
                    .accessibilityAddTraits(.isHeader)
                ForEach(fears.prefix(3)) { fear in
                    ReassuranceCard(fear: fear)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footerButton("Continue", fade: .clear, action: onContinue)
    }
}
