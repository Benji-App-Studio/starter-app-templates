import SwiftUI

/// The last fourteen days: the bar chart, then average, days logged and days on target.
struct TwoWeekPanel: View {
    let days: [ChartDay]
    let target: Int
    let today: Int

    var body: some View {
        let logged = days.filter { $0.calories > 0 }
        let average = logged.isEmpty ? 0 : Int((Double(logged.reduce(0) { $0 + $1.calories }) / Double(logged.count)).rounded())
        let onTarget = logged.count(where: { $0.calories <= target })

        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text("Last two weeks")
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.sm)
                Text("kcal a day")
                    .font(Theme.Typeface.gramsSmall)
                    .foregroundStyle(Theme.secondary)
            }
            LabelRule(weight: Theme.Rule.medium)
            DailyBarChart(days: days, target: target, today: today)
                .padding(.top, Theme.Spacing.xs)
            LabelRule(color: Theme.hairline)
            if logged.isEmpty {
                Text("Nothing logged in the last two weeks. Your older days are listed below.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                AdaptiveStack {
                    HistoryStat(value: average.formatted(), name: "average")
                    HistoryStat(value: logged.count.formatted(), name: logged.count == 1 ? "day logged" : "days logged")
                    HistoryStat(value: "\(onTarget) of \(logged.count)", name: "on target")
                }
            }
        }
    }
}
