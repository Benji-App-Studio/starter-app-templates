import SwiftUI

/// The last fourteen days: the bar chart against the target, then a boxed row of average, days
/// logged and days on target. With nothing logged yet the chart still prints its target line and
/// the box shows dashes, so the screen keeps its shape.
struct TwoWeekPanel: View {
    let days: [ChartDay]
    let target: Int
    let today: Int
    /// Whether anything has ever been logged in the last 90 days.
    var hasAnyDays = true

    var body: some View {
        let logged = days.filter { $0.calories > 0 }
        let average = logged.isEmpty ? 0 : Int((Double(logged.reduce(0) { $0 + $1.calories }) / Double(logged.count)).rounded())
        let onTarget = logged.count(where: { $0.calories <= target })

        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text("Last two weeks")
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Theme.Spacing.sm)
                Text("kcal a day")
                    .font(Theme.Typeface.gramsSmall)
                    .foregroundStyle(Theme.secondary)
            }
            LabelRule(weight: Theme.Rule.medium)
            DailyBarChart(days: days, target: target, today: today)
                .padding(.top, Theme.Spacing.xs)

            AdaptiveStack(spacing: 0, stackedSpacing: 0) {
                HistoryStat(value: logged.isEmpty ? "–" : average.formatted(), name: "average")
                StatDivider()
                HistoryStat(value: logged.count.formatted(), name: logged.count == 1 ? "day logged" : "days logged")
                StatDivider()
                HistoryStat(value: logged.isEmpty ? "–" : "\(onTarget) of \(logged.count)", name: "on target")
            }
            .fixedSize(horizontal: false, vertical: true)
            .overlay {
                Rectangle()
                    .strokeBorder(Theme.ink, lineWidth: Theme.Rule.frame)
            }
            .padding(.top, Theme.Spacing.xs)

            if logged.isEmpty {
                Text(hasAnyDays
                    ? "Nothing logged in the last two weeks. Your older days are listed below."
                    : "Log a meal and today's bar appears here, measured against your \(target.formatted()) kcal target.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
