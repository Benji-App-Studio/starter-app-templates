import SwiftUI

/// "We know that quitting smoking can seem daunting." — a card for each fear picked, up to three.
struct ReassuranceStep: View {
    let fears: [Fear]
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("We know that quitting smoking can seem daunting.")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.accentInk)
                    .accessibilityAddTraits(.isHeader)
                Text("Here's how Clearstreak helps with what worries you most.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                ForEach(fears.prefix(3)) { fear in
                    ReassuranceCard(fear: fear)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footerButton("Continue", action: onContinue)
    }
}
