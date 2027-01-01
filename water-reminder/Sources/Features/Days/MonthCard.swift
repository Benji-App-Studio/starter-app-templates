import SwiftUI

/// A month of small glasses. Tap one to see the day.
struct MonthCard: View {
    let book: DayBook
    let today: String
    @Binding var selected: String
    @State private var month: Date
    @State private var direction: CGFloat = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(book: DayBook, today: String, selected: Binding<String>) {
        self.book = book
        self.today = today
        _selected = selected
        _month = State(initialValue: DayKey.date(for: selected.wrappedValue))
    }

    private var calendar: Calendar { .current }
    private var start: Date { calendar.dateInterval(of: .month, for: month)?.start ?? month }
    private var isLast: Bool { calendar.isDate(month, equalTo: DayKey.date(for: today), toGranularity: .month) }
    private var isFirst: Bool {
        guard let first = book.firstDay else { return isLast }
        return start <= (calendar.dateInterval(of: .month, for: DayKey.date(for: min(first, today)))?.start ?? start)
    }

    var body: some View {
        Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
            HStack(spacing: 0) {
                CardTitle(month.formatted(.dateTime.month(.wide).year()))
                    .padding(.leading, Theme.Spacing.xxs)
                    .contentTransition(.identity)
                Spacer(minLength: Theme.Spacing.xs)
                arrow("chevron.left", "Month before", isOff: isFirst) { turn(-1) }
                arrow("chevron.right", "Next month", isOff: isLast) { turn(1) }
            }
            HStack(spacing: 0) {
                ForEach(Array(weekdays.enumerated()), id: \.offset) { _, name in
                    Text(name).font(.caption2.weight(.bold)).foregroundStyle(Theme.secondary).frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                ForEach(0..<lead, id: \.self) { _ in Color.clear.frame(height: 1) }
                ForEach(keys, id: \.self) { key in cell(key) }
            }
            .id(start)
            .transition(reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: direction > 0 ? .trailing : .leading), removal: .move(edge: direction > 0 ? .leading : .trailing)))
            .frame(maxWidth: .infinity)
            .clipped()
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func cell(_ key: String) -> some View {
        let isFuture = key > today
        let share = isFuture ? 0 : book.day(key, today: today).share
        let isSelected = key == selected
        return Button { selected = key } label: {
            VStack(spacing: 2) {
                SmallGlass(share: share, isDim: isFuture)
                    .frame(height: 34)
                Text(DayKey.date(for: key).formatted(.dateTime.day()))
                    .font(.caption2.weight(isSelected || key == today ? .heavy : .medium))
                    .foregroundStyle(isSelected ? Theme.onAccent : isFuture ? Theme.secondary.opacity(0.6) : Theme.ink)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(isSelected ? Theme.accent : key == today ? Theme.well : .clear, in: .capsule)
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .disabled(isFuture)
        .accessibilityLabel(DayKey.date(for: key).formatted(.dateTime.weekday(.wide).day().month(.wide)))
        .accessibilityValue("\(Int(share * 100)) percent")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHidden(isFuture)
    }

    private func arrow(_ symbol: String, _ name: String, isOff: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.bold))
                .foregroundStyle(isOff ? Theme.line : Theme.accent)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .disabled(isOff)
        .accessibilityLabel(name)
    }

    private func turn(_ by: Int) {
        direction = CGFloat(by)
        withAnimation(Motion.arrive) { month = calendar.date(byAdding: .month, value: by, to: start) ?? month }
    }

    private var weekdays: [String] {
        let names = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(names[first...] + names[..<first])
    }

    private var lead: Int { (calendar.component(.weekday, from: start) - calendar.firstWeekday + 7) % 7 }

    private var keys: [String] {
        let count = calendar.range(of: .day, in: .month, for: start)?.count ?? 30
        let first = DayKey.key(for: start)
        // The running month ends with this week: rows of empty glasses ahead say nothing.
        let weekEnd = DayKey.adding((calendar.firstWeekday + 13 - calendar.component(.weekday, from: DayKey.date(for: today))) % 7, to: today)
        return (0..<count).map { DayKey.adding($0, to: first) }.filter { $0 <= weekEnd || !isLast }
    }
}
