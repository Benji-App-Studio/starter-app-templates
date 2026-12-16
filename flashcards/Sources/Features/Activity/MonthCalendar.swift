import SwiftUI

struct MonthCalendar: View {
    @Binding var month: Date
    let streak: Streak

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }

    private var days: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let weekday = calendar.component(.weekday, from: month)
        let leading = (weekday - calendar.firstWeekday + 7) % 7
        let dates = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: month) }
        return Array(repeating: nil, count: leading) + dates
    }

    private var activeCount: Int { days.compactMap { $0 }.filter(streak.isActive).count }

    private var symbols: [String] {
        let symbols = calendar.veryShortWeekdaySymbols
        return Array(symbols[1...] + symbols[..<1])
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                Button { shift(-1) } label: {
                    Label("Previous month", systemImage: "chevron.left")
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
                Spacer()
                VStack(spacing: 0) {
                    Text(month.formatted(.dateTime.month(.wide).year()))
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(activeCount == 1 ? "1 active day" : "\(activeCount) active days")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText())
                }
                Spacer()
                Button { shift(1) } label: {
                    Label("Next month", systemImage: "chevron.right")
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
                    .disabled(calendar.isDate(month, equalTo: .now, toGranularity: .month))
            }
            .foregroundStyle(Theme.accent)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xxs), count: 7), spacing: Theme.Spacing.xxs) {
                ForEach(symbols.indices, id: \.self) { index in
                    Text(symbols[index])
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.muted)
                        .frame(height: 20)
                }
                ForEach(days.indices, id: \.self) { index in
                    if let day = days[index] {
                        let active = streak.isActive(day)
                        let isToday = calendar.isDateInToday(day)
                        Text("\(calendar.component(.day, from: day))")
                            .font(Theme.Typeface.callout.weight(active ? .bold : .regular))
                            .monospacedDigit()
                            .foregroundStyle(active ? .white : Theme.ink)
                            .frame(maxWidth: .infinity, minHeight: 36)
                            .background {
                                Circle()
                                    .fill(active ? Theme.peach : .clear)
                                    .overlay { Circle().strokeBorder(isToday ? Theme.accent : .clear, lineWidth: 2) }
                                    .frame(width: 36, height: 36)
                            }
                            .accessibilityLabel("\(day.formatted(date: .long, time: .omitted)), \(active ? "studied" : "no study")")
                    } else {
                        Color.clear.frame(minHeight: 36)
                    }
                }
            }
            // Fixed day cells: past xxxLarge the numbers would not fit their circles.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .id(month)
            .transition(.opacity)
        }
        .animation(Motion.step, value: month)
        .haptic(.selection, trigger: month)
    }

    private func shift(_ value: Int) {
        if let next = calendar.date(byAdding: .month, value: value, to: month) { month = next }
    }
}
