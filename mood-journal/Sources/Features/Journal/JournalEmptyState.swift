import SwiftUI

/// An empty year: one drawing, one sentence, one action.
struct JournalEmptyState: View {
    let year: Int
    let isCurrentYear: Bool
    let onCheckIn: () -> Void

    var body: some View {
        ContentUnavailableView {
            VStack(spacing: Theme.Spacing.md) {
                EmptyJournalDrawing()
                Text(isCurrentYear ? "No days written yet" : "Nothing from \(String(year))")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
            }
        } description: {
            Text(isCurrentYear ? "Your first check-in becomes the first colored square." : "Pick a square to add a day from memory.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
        } actions: {
            if isCurrentYear {
                SecondaryButton(title: "Check in today", action: onCheckIn)
                    .frame(maxWidth: Theme.Size.emptyAction)
            }
        }
    }
}
