import SwiftUI

/// A month of day circles with ‹ › to page. `level` returns 0…1 for how much of the day was done,
/// or nil when nothing was due; full days are filled, part days tinted.
struct MonthCalendar: View {
    let color: HabitColor
    var compact = false
    let level: (Date) -> Double?

    @State private var month = DayMath.calendar.dateInterval(of: .month, for: .now)?.start ?? .now

    private var cells: [Date?] {
        let calendar = DayMath.calendar
        let count = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        let lead = (DayMath.weekday(month) + 6) % 7
        return Array(repeating: nil, count: lead) + (0..<count).map { DayMath.addDays(month, $0) }
    }

    var body: some View {
        VStack(spacing: compact ? Theme.Spacing.xxs : Theme.Spacing.sm) {
            if !compact { header }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: compact ? 2 : Theme.Spacing.xxs), count: 7), spacing: compact ? 2 : Theme.Spacing.xxs) {
                if !compact {
                    ForEach(Weekdays.weekOrder, id: \.self) { day in
                        Text(Weekdays.letter(day))
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.muted)
                    }
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { _, date in
                    if let date { cell(date) } else { Color.clear.frame(height: 1) }
                }
            }
            // A new month crossfades in; paging is navigation, so it plays no haptic.
            .id(month)
            .transition(.opacity)
        }
        .animation(Motion.quick, value: month)
    }

    private var header: some View {
        HStack {
            Button { page(-1) } label: {
                Image(systemName: "chevron.left").frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget).contentShape(.rect)
            }
            .accessibilityLabel("Previous month")
            Spacer()
            Text(month.formatted(.dateTime.month(.wide).year()))
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
            Spacer()
            Button { page(1) } label: {
                Image(systemName: "chevron.right").frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget).contentShape(.rect)
            }
            .accessibilityLabel("Next month")
            .disabled(DayMath.daysBetween(.now, month) > 0)
        }
        .font(Theme.Typeface.bodyStrong)
        .foregroundStyle(Theme.ink)
        .buttonStyle(PressStyle())
    }

    private func cell(_ date: Date) -> some View {
        let value = DayMath.daysBetween(date, .now) >= 0 ? level(date) : nil
        let size = compact ? Theme.Size.yearCell + Theme.Spacing.xxs : Theme.Size.calendarCell
        return ZStack {
            // Compact cards keep a faint dot for every day, so a month never looks empty.
            Circle().fill(value.map { $0 >= 1 ? color.solid : ($0 > 0 ? color.fill : color.tint) } ?? (compact ? Theme.track : .clear))
            if !compact {
                Text(date.formatted(.dateTime.day()))
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle((value ?? 0) >= 1 ? Theme.onAccent : Theme.ink)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement()
        .accessibilityLabel(date.formatted(date: .abbreviated, time: .omitted))
        .accessibilityValue(value.map { $0 >= 1 ? "Done" : "Not done" } ?? (date > .now ? "Upcoming" : "Not due"))
        .accessibilityHidden(compact)
    }

    private func page(_ delta: Int) {
        month = DayMath.calendar.date(byAdding: .month, value: delta, to: month) ?? month
    }
}
