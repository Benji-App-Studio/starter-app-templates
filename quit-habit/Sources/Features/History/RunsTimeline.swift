import SwiftUI

/// Every run on the calendar, from the first start to today: each run a stretch of trail green on
/// the track (the one going now in full green, ended ones quieter), with a cut where a slip ended
/// one and the next began. Time without a counter shows as bare track.
struct RunsTimeline: View {
    let attempts: [Attempt]
    let now: Date

    var body: some View {
        let first = attempts.map(\.startedAt).min() ?? now
        let span = max(now.timeIntervalSince(first), DurationParts.minute)
        let runs = attempts
            .sorted { $0.startedAt < $1.startedAt }
            .map { attempt in
                (
                    start: max(0, attempt.startedAt.timeIntervalSince(first) / span),
                    end: min(1, (attempt.endedAt ?? now).timeIntervalSince(first) / span),
                    isCurrent: attempt.isCurrent
                )
            }
        let slips = attempts.count { !$0.isCurrent }
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Canvas { context, size in
                let height = size.height
                context.fill(Capsule().path(in: CGRect(origin: .zero, size: size)), with: .color(Theme.sunken))
                for (index, run) in runs.enumerated() {
                    var start = run.start * size.width + (index > 0 ? Theme.Size.timelineCut / 2 : 0)
                    var end = run.end * size.width - (index < runs.count - 1 ? Theme.Size.timelineCut / 2 : 0)
                    // A run too short to see still shows as a round stop.
                    if end - start < height {
                        let middle = (start + end) / 2
                        start = min(max(0, middle - height / 2), size.width - height)
                        end = start + height
                    }
                    let stretch = CGRect(x: start, y: 0, width: end - start, height: height)
                    context.fill(Capsule().path(in: stretch), with: .color(run.isCurrent ? Theme.accent : Theme.pastRun))
                }
            }
            .frame(height: Theme.Size.timeline)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text(first, format: .dateTime.month(.abbreviated).day())
                Spacer(minLength: Theme.Spacing.xs)
                Text("Today")
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .monospacedDigit()
            .lineLimit(1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Runs since \(first.formatted(.dateTime.month(.wide).day()))")
        .accessibilityValue(slips == 0 ? "One run, no slips yet." : "\(runs.count) runs, with \(slips) \(slips == 1 ? "slip" : "slips") between them.")
    }
}
