import Charts
import SwiftUI

/// Rank over time: one point per week, the overall tier on a Stone-to-Legend axis.
struct RankHistoryChart: View {
    let points: [RankHistoryPoint]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Rank over time")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if points.count < 2 {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Text("Finish placements and train another week. Your climb shows up here.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "hourglass")
                        .font(Theme.Icon.large)
                        .foregroundStyle(Theme.gold)
                        .accessibilityHidden(true)
                }
            } else {
                Chart(points) { point in
                    LineMark(x: .value("Week", point.weekStart), y: .value("Tier", point.tier.rawValue))
                        .foregroundStyle(Theme.select)
                        .lineStyle(StrokeStyle(lineWidth: Theme.Line.chart))
                        .interpolationMethod(.monotone)
                    PointMark(x: .value("Week", point.weekStart), y: .value("Tier", point.tier.rawValue))
                        .foregroundStyle(point.tier.ranksTint)
                }
                .chartPlotStyle { $0.plotSweep() }
                .chartYScale(domain: RankTier.stone.rawValue...RankTier.legend.rawValue)
                .chartYAxis {
                    AxisMarks(values: RankTier.allCases.map(\.rawValue)) { value in
                        AxisGridLine().foregroundStyle(Theme.hairline)
                        AxisValueLabel {
                            if let raw = value.as(Int.self), let tier = RankTier(rawValue: raw) {
                                Text(tier.title).font(Theme.Typeface.axis).foregroundStyle(Theme.muted)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .weekOfYear, count: 2)) { _ in
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                            .font(Theme.Typeface.axis)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .frame(height: Theme.Size.chart)
                .accessibilityLabel("Overall rank by week, now \(points.last?.tier.title ?? "")")
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardBackground()
    }
}
