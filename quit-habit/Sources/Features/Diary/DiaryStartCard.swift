import SwiftUI

/// Shown until the person has written something about a day: what the Diary is for and two ways in.
struct DiaryStartCard: View {
    let onCheckIn: () -> Void
    let onMemory: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Art.duoNotepad.image
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.emptyArt)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Your diary starts here")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Text("Check in each day, log the cravings you beat and write notes to yourself. They all land on this timeline, newest first.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: "Check in today", action: onCheckIn)
                QuietButton(title: "Write a note to myself", action: onMemory)
            }
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.lg)
    }
}
