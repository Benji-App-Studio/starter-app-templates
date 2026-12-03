import Charts
import SwiftData
import SwiftUI

/// Calories per day against the goal over 7, 30 or 90 days, and how the macros split compared with
/// the goal. Deeper insights sit behind the subscription.
struct NutritionSection: View {
    @Environment(AppModel.self) private var model
    @Query private var logs: [FoodLog]
    @State private var range = 7
    @State private var showsUpsell = false

    private var days: [DayCalories] {
        let today = DayKey.today
        let first = DayKey.shift(today, by: -(range - 1))
        var sums: [Int: Int] = [:]
        for log in logs where log.day >= first { sums[log.day, default: 0] += log.calories }
        return (0..<range).map { offset in
            let day = DayKey.shift(first, by: offset)
            return DayCalories(day: day, calories: sums[day] ?? 0)
        }
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            if !model.entitled {
                Button { showsUpsell = true } label: {
                    HStack {
                        LockBadge()
                        Text("Get more insight into your meals")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.lemon, in: .rect(cornerRadius: Theme.Radius.card))
                }
                .buttonStyle(.plain)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Goal (Cal)")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Picker("Range", selection: $range) {
                    Text("7 days").tag(7)
                    Text("30 days").tag(30)
                    Text("90 days").tag(90)
                }
                .pickerStyle(.segmented)
                Chart {
                    ForEach(days) { item in
                        BarMark(x: .value("Day", item.date, unit: .day), y: .value("Calories", item.calories))
                            .foregroundStyle(item.calories > model.dailyTarget ? Theme.over : Theme.accent)
                            .clipShape(.rect(cornerRadius: 3))
                    }
                    RuleMark(y: .value("Goal", model.dailyTarget))
                        .foregroundStyle(Theme.muted)
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                }
                .frame(height: 200)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            macroBreakdown
        }
        .sheet(isPresented: $showsUpsell) { UpsellSheet() }
    }

    private var macroBreakdown: some View {
        let recent = logs.filter { $0.day >= DayKey.shift(DayKey.today, by: -(range - 1)) }
        let eaten = Totals(recent)
        let goal = model.macroTargets
        let slices: [(String, Double, Double, Color)] = [
            ("Carbs", eaten.carbs * 4, goal.carbs * 4, Theme.carbs),
            ("Protein", eaten.protein * 4, goal.protein * 4, Theme.protein),
            ("Fat", eaten.fat * 9, goal.fat * 9, Theme.fat),
        ]
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Macronutrient breakdown")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.lg) {
                ZStack {
                    Chart(slices, id: \.0) { slice in
                        SectorMark(angle: .value("Goal", slice.2), innerRadius: .ratio(0.45), outerRadius: .ratio(0.68), angularInset: 1)
                            .foregroundStyle(slice.3.opacity(0.45))
                    }
                    if eaten.entries > 0 {
                        Chart(slices, id: \.0) { slice in
                            SectorMark(angle: .value("Eaten", slice.1), innerRadius: .ratio(0.74), angularInset: 1)
                                .foregroundStyle(slice.3)
                        }
                    }
                }
                .frame(width: 140, height: 140)
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    ForEach(slices, id: \.0) { slice in
                        Label { Text(slice.0) } icon: { Image(systemName: "circle.fill").foregroundStyle(slice.3) }
                            .labelStyle(DotLabelStyle())
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.body)
                    }
                    Text("Inner: my goal\nOuter: what I ate")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
