import SwiftUI

/// "Calendar": the last seven days, with the cover of what was read on each day.
struct CalendarStrip: View {
    let sessions: [ReadingSession]
    let onMore: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                SectionLabel(title: "Calendar")
                Spacer()
                Button("See More", action: onMore)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .frame(minHeight: Theme.Size.tapTarget)
            }
            HStack(alignment: .top, spacing: Theme.Spacing.xxs) {
                ForEach(-6...0, id: \.self) { offset in
                    let date = DayKey.date(daysFromToday: offset)
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(date.formatted(.dateTime.weekday(.abbreviated)))
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.muted)
                        Text(date.formatted(.dateTime.day()))
                            .font(Theme.Typeface.label)
                            .monospacedDigit()
                            .foregroundStyle(offset == 0 ? Theme.accent : Theme.ink)
                        DayCover(book: book(on: date), width: Theme.Size.thumbCoverWidth)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(date.formatted(date: .complete, time: .omitted)): \(book(on: date)?.title ?? "no reading")")
                }
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .card()
    }

    private func book(on date: Date) -> Book? {
        let day = DayKey.number(for: date)
        return sessions.filter { DayKey.number(for: $0.date) == day }.max { $0.seconds < $1.seconds }?.book
    }
}
