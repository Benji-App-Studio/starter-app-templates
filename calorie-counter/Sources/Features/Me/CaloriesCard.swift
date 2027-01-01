import Charts
import SwiftData
import SwiftUI

/// Calories of the last seven or 28 days next to the goal, and with Premium the average of the values below.
struct CaloriesCard: View {
    let today: Int
    @Environment(AppModel.self) private var model
    @State private var span = 7
    @State private var lock: PremiumLock?
    @Query private var logs: [FoodLog]

    init(today: Int) {
        self.today = today
        let first = DayKey.shift(today, by: -27)
        _logs = Query(filter: #Predicate { $0.day >= first && $0.day <= today })
    }

    var body: some View {
        let first = DayKey.shift(today, by: 1 - span)
        let shown = logs.filter { $0.day >= first }
        let sums = Dictionary(shown.map { ($0.day, $0.calories) }, uniquingKeysWith: +)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Calories").font(Theme.Typeface.heading).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            Picker("Days", selection: $span) {
                Text("7 days").tag(7)
                Text("28 days").tag(28)
            }
            .pickerStyle(.segmented)
            if sums.isEmpty {
                Text("Log a food and your days stand here side by side.").font(Theme.Typeface.body).foregroundStyle(Theme.body)
            } else {
                chart(sums, first: first)
                average(shown, days: Set(shown.map(\.day)))
            }
        }
        .card()
        .paywall($lock)
    }

    private func chart(_ sums: [Int: Int], first: Int) -> some View {
        let days = (0..<span).map { DayKey.shift(first, by: $0) }
        return Chart {
            ForEach(days, id: \.self) { day in
                BarMark(x: .value("Day", DayKey.date(for: day), unit: .day), y: .value("Calories", sums[day] ?? 0), width: .ratio(0.62))
                    .cornerRadius(span == 7 ? 8 : 3)
                    .foregroundStyle(day == today ? Theme.accent : Theme.accent.opacity(0.55))
                    .accessibilityLabel(DayKey.title(for: day, today: today))
            }
            RuleMark(y: .value("Goal", model.dailyTarget))
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 6]))
                .foregroundStyle(Theme.ink)
        }
        .chartXAxis { AxisMarks(values: .stride(by: .day, count: span == 7 ? 1 : 7)) { _ in
            AxisValueLabel(format: span == 7 ? .dateTime.weekday(.narrow) : .dateTime.month(.abbreviated).day(), centered: span == 7)
                .font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
        } }
        .chartYAxis { AxisMarks(values: .automatic(desiredCount: 3)) { _ in
            AxisGridLine().foregroundStyle(Theme.hairline)
            AxisValueLabel().font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
        } }
        .frame(height: 170)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// Today counts only when there is no other day: it is not over yet.
    @ViewBuilder private func average(_ logs: [FoodLog], days: Set<Int>) -> some View {
        let past = days.subtracting([today])
        let counted = past.isEmpty ? days : past
        let totals = Totals(logs.filter { counted.contains($0.day) }).perDay(counted.count)
        Text("\(totals.calories.formatted()) kcal on a normal day, from \(counted.count.counted("logged day")). The dotted line is your goal.")
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.body)
        RowLine()
        if model.entitled {
            NutrientRows(totals: totals, calories: model.dailyTarget, saltFirst: model.answers.care.hasHighBloodPressure)
        } else {
            Button("Fibre, sugars, fat and salt", systemImage: "lock.fill") { lock = .nutrients }.buttonStyle(.chip)
        }
    }
}
