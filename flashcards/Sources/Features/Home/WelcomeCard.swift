import SwiftUI

/// Home without decks: the open box and the two ways to fill it.
struct WelcomeCard: View {
    let onBrowse: () -> Void
    let onCreate: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image("art-box")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 250)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Fill your first box")
                    .font(Theme.Typeface.statement)
                    .accessibilityAddTraits(.isHeader)
                Text("Take a ready-made deck from the library, or write your own cards.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(.white.opacity(0.85))
            }
            .multilineTextAlignment(.center)
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: "Browse the library", look: .paper, action: onBrowse)
                Button(action: onCreate) {
                    Text("Make my own deck")
                        .font(Theme.Typeface.headline)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
        }
        .foregroundStyle(.white)
        .padding(Theme.Spacing.lg)
        .background(Theme.today, in: .rect(cornerRadius: Theme.Radius.flashcard))
    }
}
