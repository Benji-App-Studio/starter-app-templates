import SwiftUI

/// The right side of a trail row: a reached date, the time to the next marker, a lock, or a planned date.
struct TrailRowDetail: View {
    let state: TrailNodeState
    let reachDate: Date
    let now: Date
    let labels: TrailLabels

    var body: some View {
        Group {
            switch (labels, state) {
            case (.planned, _):
                Text(reachDate, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day())
                    .foregroundStyle(state == .next ? Theme.goldInk : Theme.secondary)
            case (.live, .reached):
                Text(reachDate, format: .dateTime.month(.abbreviated).day())
                    .foregroundStyle(Theme.accent)
            case (.live, .next):
                Text("in \(DurationText.long(reachDate.timeIntervalSince(now)))")
                    .foregroundStyle(Theme.goldInk)
            case (.live, .locked):
                Image(systemName: "lock")
                    .foregroundStyle(Theme.muted)
                    .accessibilityLabel("Locked")
            }
        }
        .font(Theme.Typeface.caption)
        .monospacedDigit()
        .lineLimit(1)
    }
}
