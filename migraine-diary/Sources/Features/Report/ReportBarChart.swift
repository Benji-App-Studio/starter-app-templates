import Charts
import SwiftUI

/// A small bar chart for the printed report.
struct ReportBarChart: View {
    let title: String
    let buckets: [BucketCount]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Theme.Print.ink)
            Chart(buckets) { bucket in
                BarMark(x: .value("Period", bucket.label), y: .value("Count", bucket.count))
                    .foregroundStyle(Theme.Print.accent)
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { _ in
                    AxisGridLine().foregroundStyle(Theme.Print.rule)
                    AxisValueLabel().font(.system(size: 7)).foregroundStyle(Theme.Print.muted)
                }
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 6)) { _ in
                    AxisValueLabel().font(.system(size: 7)).foregroundStyle(Theme.Print.muted)
                }
            }
            .frame(height: 110)
        }
    }
}
