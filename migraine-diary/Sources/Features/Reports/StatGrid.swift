import SwiftUI

/// The headline numbers for a period, two to a row.
struct StatGrid: View {
    let stats: DiaryStats

    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            StatTile(value: "\(stats.count)", label: stats.count == 1 ? "Attack" : "Attacks", symbol: "bolt")
            StatTile(value: "\(stats.attackDays.count)", label: "Days with an attack", symbol: "calendar")
            StatTile(value: "\(stats.medicationDays.count)", label: "Days with medication", symbol: "pills")
            StatTile(value: stats.averagePain.map { $0.formatted(.number.precision(.fractionLength(1))) } ?? "–",
                     label: "Average pain", symbol: "gauge.with.dots.needle.50percent")
        }
    }
}
