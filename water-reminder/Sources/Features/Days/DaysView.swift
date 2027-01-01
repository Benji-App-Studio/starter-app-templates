import SwiftUI

/// The days behind you: the row you are on, a month of glasses, your hours, and each day's drinks.
struct DaysView: View {
    let book: DayBook
    @Environment(DayClock.self) private var clock
    @Environment(HydrationSettings.self) private var settings
    @Environment(Navigator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var day = DayKey.key()

    var body: some View {
        Page(title: "Days") {
            facts
            MonthCard(book: book, today: clock.today, selected: $day)
            DayCard(title: title, intake: book.day(day, today: clock.today), unit: settings.unit,
                    onDrink: { navigator.sheet = .change($0) }, onAdd: { navigator.sheet = .drinks(day: day) })
            HoursCard(book: book, today: clock.today, unit: settings.unit)
        }
        .onChange(of: clock.today) { day = clock.today }
    }

    private var title: String {
        if day == clock.today { return "Today" }
        if day == DayKey.adding(-1, to: clock.today) { return "Yesterday" }
        return DayKey.date(for: day).formatted(.dateTime.weekday(.wide).day().month(.wide))
    }

    private var facts: some View {
        let week = DayKey.recent(7, endingOn: clock.today).compactMap { book.days[$0] == nil ? nil : book.day($0, today: clock.today) }
        let streak = book.streak(today: clock.today)
        let average = week.isEmpty ? 0 : week.reduce(0) { $0 + $1.hydrationMl } / week.count
        return Card(spacing: 0) {
            let layout = textSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
                : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.sm))
            layout {
                fact(streak.formatted(), streak == 1 ? "full day in a row" : "full days in a row", Theme.ring)
                fact(Volume.value(average, in: settings.unit).formatted(), "\(settings.unit.symbol) a day this week", Theme.accent)
                fact("\(week.count { $0.isComplete })/7", "glasses full", Theme.ink)
            }
        }
    }

    private func fact(_ number: String, _ text: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(number).font(Theme.Typeface.number).foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.7)
            Text(text).font(Theme.Typeface.small).foregroundStyle(Theme.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
