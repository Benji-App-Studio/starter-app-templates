import SwiftUI

/// The days of one month. A day with a record fills with its highest pain colour, or a neutral
/// colour when no pain was logged; today is outlined; the picked day gets a ring.
struct PainCalendar: View {
    let month: Date
    let painByDay: [Date: Int]
    let attackDays: Set<Date>
    @Binding var selectedDay: Date?

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xxs), count: 7)

    private var cells: [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: month),
              let count = calendar.range(of: .day, in: .month, for: month)?.count else { return [] }
        let firstWeekday = calendar.component(.weekday, from: interval.start)
        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7
        let days = (0..<count).compactMap { calendar.date(byAdding: .day, value: $0, to: interval.start) }
        return Array(repeating: nil, count: leading) + days
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let start = calendar.firstWeekday - 1
        return Array(symbols[start...] + symbols[..<start])
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.xxs) {
            ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.faint)
                    .accessibilityHidden(true)
            }
            ForEach(Array(cells.enumerated()), id: \.offset) { _, day in
                if let day {
                    cell(day)
                } else {
                    Color.clear.frame(height: Theme.Size.dayCell)
                }
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func cell(_ day: Date) -> some View {
        let pain = painByDay[day]
        let hasAttack = attackDays.contains(day)
        let isToday = calendar.isDateInToday(day)
        let isPicked = selectedDay == day
        let future = day > .now
        return Button {
            selectedDay = isPicked ? nil : day
        } label: {
            Text(day, format: .dateTime.day())
                .font(Theme.Typeface.caption.monospacedDigit().weight(hasAttack ? .semibold : .regular))
                .foregroundStyle(ink(pain: pain, hasAttack: hasAttack, future: future))
                .frame(maxWidth: .infinity, minHeight: Theme.Size.dayCell)
                .background(fill(pain: pain, hasAttack: hasAttack), in: .circle)
                .overlay {
                    if isPicked {
                        Circle().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.selected)
                    } else if isToday {
                        Circle().strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected)
                    }
                }
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .disabled(future)
        .accessibilityLabel(accessibility(day, pain: pain, hasAttack: hasAttack))
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }

    private func fill(pain: Int?, hasAttack: Bool) -> Color {
        if let pain { return Theme.pain(pain) }
        return hasAttack ? Theme.painUnlogged : .clear
    }

    private func ink(pain: Int?, hasAttack: Bool, future: Bool) -> Color {
        if let pain { return Theme.onPain(pain) }
        if hasAttack { return Theme.onPainUnlogged }
        return future ? Theme.faint : Theme.ink
    }

    private func accessibility(_ day: Date, pain: Int?, hasAttack: Bool) -> String {
        let date = day.formatted(.dateTime.weekday(.wide).day().month(.wide))
        if let pain { return "\(date), attack, highest pain \(pain)" }
        return hasAttack ? "\(date), attack, pain not logged" : date
    }
}
