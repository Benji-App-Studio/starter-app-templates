import SwiftUI

/// One finished routine in the history list.
struct HistoryRow: View {
    let record: SessionRecord

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: record.routineKind.symbol)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.small))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(record.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(record.date, format: .dateTime.weekday(.abbreviated).day().month().hour().minute())
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer(minLength: Theme.Spacing.xs)
            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Text(Duration.seconds(record.seconds).formatted(.time(pattern: .minuteSecond)))
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                Text("\(record.reps) reps")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}
