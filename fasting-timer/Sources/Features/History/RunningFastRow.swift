import SwiftUI

/// The running fast at the top of the list: its moon in dawn blue (gold once the goal is reached),
/// the hour it is in, and when it started. Tapping it opens the start time.
struct RunningFastRow: View {
    let fast: Fast
    let now: Date

    var body: some View {
        let reached = fast.isGoalReached(at: now)
        let elapsed = fast.duration(at: now)
        HStack(spacing: Theme.Spacing.sm) {
            Moon(kind: reached ? .reached : .running(fast.progress(at: now)), isToday: true)
                .frame(width: Theme.Size.rowMoon, height: Theme.Size.rowMoon)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(reached ? "Goal reached, still fasting" : "Running, hour \(Int(elapsed / 3600) + 1) of \(fast.goalHours)")
                    .font(Theme.Typeface.ratio)
                    .monospacedDigit()
                    .foregroundStyle(reached ? Theme.gold : Theme.ink)
                Text("\(FastFormat.day(fast.startedAt, now: now)), from \(FastFormat.time(fast.startedAt)), \(fast.protocolID) plan")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .lineLimit(2)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .frame(minHeight: Theme.Size.listRow)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Edit the start time")
    }
}
