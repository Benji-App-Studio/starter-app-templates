import SwiftUI

/// "Day 5, Dec 7 ........ Still free to cancel". A nil day is today.
struct TrialLine: View {
    let day: Int?
    let value: String

    private var label: String {
        guard let day else { return "Today" }
        let date = Calendar.current.date(byAdding: .day, value: day, to: .now) ?? .now
        return "Day \(day), \(date.formatted(.dateTime.month(.abbreviated).day()))"
    }

    var body: some View {
        VStack(spacing: 0) {
            LeaderRow(label: label) {
                Text(value)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
            }
            .padding(.vertical, Theme.Spacing.sm)
            Rule()
        }
    }
}
