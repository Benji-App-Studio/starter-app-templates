import SwiftUI

/// A label, a time and the day it falls on, aligned to the leading edge.
struct Fact: View {
    let label: String
    let date: Date
    let now: Date
    var highlighted = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            Text(FastFormat.time(date))
                .font(Theme.Typeface.fact)
                .monospacedDigit()
                .foregroundStyle(highlighted ? Theme.gold : Theme.ink)
                .contentTransition(.opacity)
            Text(FastFormat.day(date, now: now))
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
