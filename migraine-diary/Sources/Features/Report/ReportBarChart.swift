import Charts
import SwiftUI

/// A small bar chart for the printed report.
struct ReportBarChart: View {
    let title: String
    let buckets: [BucketCount]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Print.gapSmall) {
            Text(title)
                .font(Theme.Print.section)
                .foregroundStyle(Theme.Print.ink)
            Chart(buckets) { bucket in
                BarMark(x: .value("Period", bucket.label), y: .value("Count", bucket.count))
                    .foregroundStyle(Theme.Print.accent)
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { _ in
                    AxisGridLine().foregroundStyle(Theme.Print.rule)
                    AxisValueLabel().font(Theme.Print.axis).foregroundStyle(Theme.Print.muted)
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    if value.index.isMultiple(of: labelStep) {
                        AxisValueLabel().font(Theme.Print.axis).foregroundStyle(Theme.Print.muted)
                    }
                }
            }
            .frame(height: Theme.Print.chartHeight)
        }
    }

    /// Label every nth period, so a 13-week chart prints a handful of dates instead of a smear.
    private var labelStep: Int {
        max(1, Int((Double(buckets.count) / Double(Theme.Print.maxAxisLabels)).rounded(.up)))
    }
}
