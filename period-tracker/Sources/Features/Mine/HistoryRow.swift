import SwiftUI

/// One logged period: when it started and ended, how long it lasted and the cycle it began.
struct HistoryRow: View {
    let span: PeriodSpan
    let cycleLength: Int?

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("\(span.start.formatted(.dateTime.month(.abbreviated).day())) – \(span.end.formatted(.dateTime.month(.abbreviated).day()))")
                    .font(Theme.Typeface.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Text(span.length == 1 ? "1 day period" : "\(span.length) day period")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer()
            Text(cycleLength.map { "\($0)-day cycle" } ?? "Current cycle")
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(cycleLength == nil ? Theme.accent : Theme.violet)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
