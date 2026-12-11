import SwiftUI

/// A month grid. Days with an entry are filled with the accent; today has a ring.
struct StreakCalendar: View {
    @Binding var month: Date
    let days: Set<Date>
    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                Text(month.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .contentTransition(.opacity)
                Spacer()
                stepButton("chevron.left", label: "Previous month", by: -1)
                stepButton("chevron.right", label: "Next month", by: 1)
                    .disabled(isCurrentMonth)
            }
            let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xxs), count: 7)
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xxs) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { _, day in
                    if let day {
                        dayCell(day)
                    } else {
                        Color.clear.frame(height: 36)
                    }
                }
            }
            .animation(Motion.quick, value: month)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .sensoryFeedback(.selection, trigger: month)
    }

    private func dayCell(_ day: Date) -> some View {
        let marked = days.contains(calendar.startOfDay(for: day))
        let isToday = calendar.isDateInToday(day)
        return Text(day.formatted(.dateTime.day()))
            .font(Theme.Typeface.subheadline.weight(marked ? .bold : .regular).monospacedDigit())
            .foregroundStyle(marked ? Theme.onAccent : Theme.ink)
            .frame(width: 36, height: 36)
            .background(marked ? Theme.accent : .clear, in: .circle)
            .overlay {
                Circle().strokeBorder(isToday && !marked ? Theme.accent : .clear, lineWidth: 1.5)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement()
            .accessibilityLabel(day.formatted(date: .long, time: .omitted))
            .accessibilityValue(marked ? "Journaled" : "")
    }

    private func stepButton(_ symbol: String, label: String, by value: Int) -> some View {
        Button {
            month = calendar.date(byAdding: .month, value: value, to: month) ?? month
        } label: {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .accessibilityLabel(label)
    }

    private var isCurrentMonth: Bool {
        calendar.isDate(month, equalTo: .now, toGranularity: .month)
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    /// Leading blanks so the first day sits under its weekday, then every day of the month.
    private var cells: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let weekday = calendar.component(.weekday, from: month)
        let blanks = (weekday - calendar.firstWeekday + 7) % 7
        let dates: [Date?] = range.compactMap { day in
            calendar.date(byAdding: .day, value: day - 1, to: month)
        }
        return Array(repeating: nil, count: blanks) + dates
    }
}
