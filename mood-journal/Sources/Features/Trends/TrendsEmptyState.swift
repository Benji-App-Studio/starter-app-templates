import SwiftUI

/// Fewer than two days in the range: one drawing, one sentence, one action.
struct TrendsEmptyState: View {
    let range: TrendRange
    let onCheckIn: () -> Void

    var body: some View {
        ContentUnavailableView {
            VStack(spacing: Theme.Spacing.md) {
                EmptyTrendDrawing()
                Text("Two days make a line")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
            }
        } description: {
            Text("Check in on a couple more days and the last \(range.label) draw themselves here.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
        } actions: {
            SecondaryButton(title: "Check in today", action: onCheckIn)
                .frame(maxWidth: Theme.Size.emptyAction)
        }
    }
}
