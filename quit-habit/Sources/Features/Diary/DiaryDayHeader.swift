import SwiftUI

/// "Today", "Yesterday" or a date above that day's entries, with how many there are.
struct DiaryDayHeader: View {
    let title: String
    let count: Int
    /// False on the first heading: the rail starts at the first entry, not above it.
    let showsRail: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Theme.Spacing.xs)
            Text(count == 1 ? "1 entry" : "\(count) entries")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
        }
        .padding(.leading, Theme.Size.timelineRail + Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.sm)
        .background(alignment: .topLeading) {
            if showsRail {
                DiaryRail()
            }
        }
    }
}
