import Foundation
import SwiftData

/// Development only: six months of believable spending, so every screen can be seen filled
/// (and photographed for the App Store listing).
enum SampleData {
    private struct Sample {
        let categoryID: String
        let note: String
        let cents: Int
        /// Day of the budget month, from 1.
        let day: Int
        let hour: Int
    }

    private static let month: [Sample] = [
        Sample(categoryID: "bills", note: "Phone plan", cents: 4500, day: 1, hour: 9),
        Sample(categoryID: "groceries", note: "Weekly shop", cents: 8640, day: 1, hour: 18),
        Sample(categoryID: "food", note: "Coffee", cents: 475, day: 2, hour: 8),
        Sample(categoryID: "transport", note: "Metro card", cents: 3300, day: 2, hour: 8),
        Sample(categoryID: "food", note: "Lunch with Sam", cents: 2340, day: 3, hour: 13),
        Sample(categoryID: "fun", note: "Cinema", cents: 2800, day: 4, hour: 20),
        Sample(categoryID: "health", note: "Pharmacy", cents: 1890, day: 5, hour: 11),
        Sample(categoryID: "food", note: "Coffee", cents: 475, day: 6, hour: 8),
        Sample(categoryID: "shopping", note: "Running shoes", cents: 11900, day: 7, hour: 15),
        Sample(categoryID: "groceries", note: "Weekly shop", cents: 7920, day: 8, hour: 18),
        Sample(categoryID: "bills", note: "Electricity", cents: 7200, day: 9, hour: 9),
        Sample(categoryID: "food", note: "Takeaway", cents: 3150, day: 10, hour: 19),
        Sample(categoryID: "fun", note: "Drinks", cents: 4200, day: 11, hour: 21),
        Sample(categoryID: "transport", note: "Taxi home", cents: 1850, day: 11, hour: 23),
        Sample(categoryID: "food", note: "Coffee", cents: 475, day: 12, hour: 8),
        Sample(categoryID: "other", note: "Birthday card", cents: 650, day: 13, hour: 16),
        Sample(categoryID: "groceries", note: "Weekly shop", cents: 9110, day: 15, hour: 18),
        Sample(categoryID: "shopping", note: "Book", cents: 1899, day: 16, hour: 12),
        Sample(categoryID: "food", note: "Brunch", cents: 2600, day: 18, hour: 11),
        Sample(categoryID: "health", note: "Gym", cents: 3900, day: 19, hour: 7),
        Sample(categoryID: "transport", note: "Fuel", cents: 5200, day: 21, hour: 17),
        Sample(categoryID: "groceries", note: "Weekly shop", cents: 8380, day: 22, hour: 18),
        Sample(categoryID: "fun", note: "Concert tickets", cents: 6500, day: 24, hour: 20),
        Sample(categoryID: "food", note: "Coffee", cents: 475, day: 26, hour: 8),
        Sample(categoryID: "bills", note: "Streaming", cents: 1599, day: 27, hour: 9),
    ]

    /// Months vary a little so the report is not flat; indexed by months back (0 = this month).
    private static let monthScale = [1.08, 0.94, 1.15, 0.9, 1.02, 1]

    /// Fills the given period and the five before it, skipping anything in the future.
    static func load(into context: ModelContext, period: BudgetPeriod, now: Date = .now) {
        for monthsBack in stride(from: 5, through: 0, by: -1) {
            let target = period.shifted(by: -monthsBack)
            let scale = monthScale[monthsBack]
            for sample in month {
                let spentAt = target.start.addingTimeInterval(
                    Double(sample.day - 1) * BudgetPeriod.secondsPerDay + Double(sample.hour) * 3_600
                )
                guard spentAt <= now else { continue }
                // Rounded to the nearest five cents, like a real till.
                let cents = Int(BudgetPlan.roundHalfUp(Double(sample.cents) * scale / 5)) * 5
                context.insert(Expense(amountCents: cents, categoryID: sample.categoryID, note: sample.note, spentAt: spentAt))
            }
        }
        try? context.save()
    }
}
