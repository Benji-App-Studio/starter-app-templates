import SwiftUI

struct HistoryRow: View {
    let fast: Fast

    var body: some View {
        TimelineView(.everyMinute) { context in
            let reached = fast.isGoalReached(at: context.date)
            HStack(spacing: Theme.Spacing.sm) {
                StageRing(progress: fast.progress(at: context.date), goalHours: fast.goalHours, size: 40, reached: reached) { EmptyView() }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(FastFormat.day(fast.startedAt, now: context.date))
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(fast.isRunning ? "Running · \(fast.protocolID)" : "\(FastFormat.time(fast.startedAt)) – \(fast.endedAt.map(FastFormat.time) ?? "") · \(fast.protocolID)")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                Spacer()
                Text(FastFormat.duration(fast.duration(at: context.date)))
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(reached ? Theme.success : Theme.ink)
            }
            .frame(minHeight: Theme.Size.tapTarget)
            .accessibilityElement(children: .combine)
            .accessibilityValue(reached ? "Goal reached" : "Goal not reached")
        }
    }
}
