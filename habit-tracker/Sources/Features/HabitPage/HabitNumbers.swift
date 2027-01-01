import SwiftUI

/// The habit's four numbers.
struct HabitNumbers: View {
    let stats: HabitStats

    var body: some View {
        NumberGrid(numbers: [
            ("In a row", stats.currentStreak.formatted()),
            ("Best run", stats.bestStreak.formatted()),
            ("Last 30 days", stats.rate30.formatted(.percent.precision(.fractionLength(0)))),
            (stats.total == 1 ? "Day done" : "Days done", stats.total.formatted()),
        ])
    }
}
