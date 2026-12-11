import SwiftData
import SwiftUI

/// "Calendar": a month at a time, with the cover of the book read on each day. Tapping a day with
/// reading opens that day's sessions.
struct CalendarView: View {
    @Query private var sessions: [ReadingSession]
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
    @State private var picked: CalendarDay?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xxs), count: 7)

    private var isCurrentMonth: Bool { calendar.isDate(month, equalTo: .now, toGranularity: .month) }

    /// Leading blanks, then every day of the month.
    private var cells: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let lead = (calendar.component(.weekday, from: month) - calendar.firstWeekday + 7) % 7
        let days = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: month) }
        return Array(repeating: nil, count: lead) + days
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.shortWeekdaySymbols
        return Array(symbols[(calendar.firstWeekday - 1)...] + symbols[..<(calendar.firstWeekday - 1)])
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                HStack {
                    IconButton(systemImage: "chevron.left", label: "Previous month") { shift(-1) }
                    Spacer()
                    Text(month.formatted(.dateTime.month(.wide).year()))
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.opacity)
                    Spacer()
                    IconButton(systemImage: "chevron.right", label: "Next month") { shift(1) }
                        .disabled(isCurrentMonth)
                        .opacity(isCurrentMonth ? Theme.disabledOpacity : 1)
                }
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(weekdaySymbols, id: \.self) { symbol in
                        Text(symbol)
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.muted)
                    }
                    ForEach(Array(cells.enumerated()), id: \.offset) { _, date in
                        if let date {
                            dayCell(date)
                        } else {
                            Color.clear.frame(height: Theme.Size.calendarCell)
                        }
                    }
                }
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .card()
                .id(month)
                .transition(.opacity)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $picked) { day in DayDetailSheet(day: day) }
        .sensoryFeedback(.selection, trigger: month)
    }

    private func dayCell(_ date: Date) -> some View {
        let day = DayKey.number(for: date)
        let onDay = sessions.filter { DayKey.number(for: $0.date) == day }
        let book = onDay.max { $0.seconds < $1.seconds }?.book
        return Button {
            picked = CalendarDay(date: date, sessions: onDay.sorted { $0.date < $1.date })
        } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(date.formatted(.dateTime.day()))
                    .font(Theme.Typeface.badge)
                    .monospacedDigit()
                    .foregroundStyle(calendar.isDateInToday(date) ? Theme.accent : Theme.muted)
                DayCover(book: book, width: Theme.Size.thumbCoverWidth - Theme.Spacing.xs)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(onDay.isEmpty)
        .accessibilityLabel("\(date.formatted(date: .complete, time: .omitted)): \(onDay.isEmpty ? "no reading" : "\(onDay.count) session\(onDay.count == 1 ? "" : "s")")")
    }

    private func shift(_ months: Int) {
        guard let next = calendar.date(byAdding: .month, value: months, to: month) else { return }
        withAnimation(Motion.animation(Motion.quick, reduceMotion: reduceMotion)) { month = next }
    }
}
