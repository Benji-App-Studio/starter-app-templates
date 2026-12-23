import Charts
import SwiftUI

/// Bars over time that grow in once when they appear. Under Reduce Motion they are drawn at once.
struct CountBarChart: View {
    let buckets: [BucketCount]
    let color: Color
    let unit: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    var body: some View {
        Chart(buckets) { bucket in
            BarMark(x: .value("Week", bucket.date, unit: buckets.count > 26 ? .month : .weekOfYear),
                    y: .value(unit.capitalized, drawn ? bucket.count : 0))
                .foregroundStyle(color.gradient)
                .clipShape(.rect(cornerRadius: Theme.Spacing.xxs))
        }
        .chartYScale(domain: 0...max(buckets.map(\.count).max() ?? 1, 1))
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { _ in
                AxisGridLine().foregroundStyle(Theme.hairline)
                AxisValueLabel().foregroundStyle(Theme.muted)
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                AxisValueLabel(format: .dateTime.day().month(.abbreviated)).foregroundStyle(Theme.muted)
            }
        }
        .frame(height: Theme.Size.chart)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(summary)
        .onAppear(perform: draw)
        .onChange(of: buckets) { draw() }
    }

    private var summary: String {
        let total = buckets.map(\.count).reduce(0, +)
        let peak = buckets.max { $0.count < $1.count }
        guard let peak, peak.count > 0 else { return "No \(unit) in this period" }
        return "\(total) \(unit) in all. Most in the week of \(peak.label), with \(peak.count)."
    }

    private func draw() {
        guard !reduceMotion else {
            drawn = true
            return
        }
        drawn = false
        withAnimation(Motion.draw.delay(Motion.drawDelay)) { drawn = true }
    }
}
