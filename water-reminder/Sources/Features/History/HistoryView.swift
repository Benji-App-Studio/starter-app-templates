import SwiftData
import SwiftUI

/// Behind the streak badge: the month as rings that fill with each day's share of the goal, the
/// streak and averages, and the chosen day's drinks to change or delete.
struct HistoryView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(DrinkLog.self) private var log
    @Environment(\.modelContext) private var context
    @Query(sort: \Drink.loggedAt) private var drinks: [Drink]
    @Query(sort: \DayGoal.day) private var dayGoals: [DayGoal]
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
    @State private var selected = DayKey.key()
    @State private var editing: Drink?
    @State private var saved = 0
    @State private var removed = 0

    private let today = DayKey.key()
    private var calendar: Calendar { .current }
    private var goalMl: Int { settings.goalMl(answers: model.answers) }
    private var byDay: [String: [Drink]] { Dictionary(grouping: drinks, by: \.day) }
    private var goals: [String: Int] { Dictionary(dayGoals.map { ($0.day, $0.goalMl) }, uniquingKeysWith: { $1 }) }

    private func intake(_ day: String) -> DayIntake {
        DayIntake(drinks: byDay[day] ?? [], goalMl: day == today ? goalMl : goals[day] ?? goalMl)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                stats
                monthCard
                dayDetail
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.background)
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.large)
        .toolbarVisibility(.visible, for: .navigationBar)
        .sheet(item: $editing) { drink in
            EditDrinkSheet(drink: drink, unit: settings.unit) { amount in
                log.update(drink, amountMl: amount, context: context)
                saved += 1
            } onDelete: {
                log.remove(drink, context: context)
                removed += 1
            }
        }
        .haptic(.selection, trigger: selected, enabled: settings.haptics)
        .haptic(.success, trigger: saved, enabled: settings.haptics)
        .haptic(.warning, trigger: removed, enabled: settings.haptics)
    }

    private var stats: some View {
        let recent = DayKey.recent(7, endingOn: today).map(intake)
        let logged = recent.filter { $0.totalMl > 0 }
        let average = logged.isEmpty ? 0 : logged.reduce(0) { $0 + $1.totalMl } / logged.count
        let streak = Streak.days(drinksByDay: byDay, goalByDay: goals, fallbackGoal: goalMl, today: today)
        return HStack(spacing: Theme.Spacing.sm) {
            stat(value: "\(streak)", label: streak == 1 ? "day streak" : "days streak", symbol: "flame.fill", tint: Theme.coral)
            stat(value: Volume.short(average, in: settings.unit), label: "7-day average", symbol: "drop.fill", tint: Theme.accent)
            stat(value: "\(recent.filter(\.isComplete).count)/7", label: "goals met", symbol: "checkmark.circle.fill", tint: Theme.mint)
        }
    }

    private func stat(value: String, label: String, symbol: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol).foregroundStyle(tint).font(Theme.Typeface.headline)
            Text(value)
                .font(Theme.Typeface.title3)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.line)
            Text(label).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
        }
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .combine)
    }

    private var monthCard: some View {
        let days = daysInMonth
        let leading = (calendar.component(.weekday, from: month) - calendar.firstWeekday + 7) % 7
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let order = (0..<7).map { (calendar.firstWeekday - 1 + $0) % 7 }
        let isCurrentMonth = calendar.isDate(month, equalTo: .now, toGranularity: .month)
        return VStack(spacing: Theme.Spacing.md) {
            HStack {
                Button { shift(-1) } label: { Image(systemName: "chevron.left").frame(width: Theme.Size.hit, height: Theme.Size.hit) }
                    .accessibilityLabel("Previous month")
                Spacer()
                Text(month.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Button { shift(1) } label: { Image(systemName: "chevron.right").frame(width: Theme.Size.hit, height: Theme.Size.hit) }
                    .accessibilityLabel("Next month")
                    .disabled(isCurrentMonth)
            }
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.accentInk)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: Theme.Spacing.sm) {
                ForEach(order, id: \.self) { index in
                    Text(symbols[index]).font(Theme.Typeface.caption2).foregroundStyle(Theme.secondary)
                }
                ForEach(0..<leading, id: \.self) { _ in Color.clear.frame(height: Theme.Size.dayCell) }
                ForEach(days, id: \.self) { day in
                    let number = Int(day.suffix(2)) ?? 0
                    Button { selected = day } label: {
                        DayCell(number: number, progress: intake(day).progress, isToday: day == today,
                                isSelected: day == selected, isFuture: day > today)
                    }
                    .buttonStyle(PressStyle())
                    .disabled(day > today)
                    .accessibilityLabel("\(DayKey.date(for: day).formatted(date: .abbreviated, time: .omitted)), \(intake(day).percent)% of goal")
                }
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .animation(Motion.quick, value: month)
    }

    private var dayDetail: some View {
        let dayIntake = intake(selected)
        let list = (byDay[selected] ?? []).sorted { $0.loggedAt > $1.loggedAt }
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text(selected == today ? "Today" : DayKey.date(for: selected).formatted(.dateTime.weekday(.wide).month().day()))
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(Volume.short(dayIntake.totalMl, in: settings.unit)) · \(dayIntake.percent)%")
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(dayIntake.isComplete ? Theme.mint : Theme.accentInk)
            }
            if list.isEmpty {
                Text("No drinks logged on this day.")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .padding(.vertical, Theme.Spacing.md)
            } else {
                VStack(spacing: 0) {
                    ForEach(list) { drink in
                        Button { editing = drink } label: {
                            DrinkRow(drink: drink, unit: settings.unit)
                                .padding(.vertical, Theme.Spacing.sm)
                                .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityHint("Change or delete")
                        if drink.id != list.last?.id {
                            Rectangle().fill(Theme.hairline).frame(height: Theme.Stroke.hairline)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            }
        }
    }

    private var daysInMonth: [String] {
        guard let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        return range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: month) }.map { DayKey.key(for: $0) }
    }

    private func shift(_ months: Int) {
        month = calendar.date(byAdding: .month, value: months, to: month) ?? month
    }
}
