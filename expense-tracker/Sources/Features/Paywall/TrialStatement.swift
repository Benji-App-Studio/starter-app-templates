import SwiftUI

/// The trial written as statement lines, with real dates: today costs nothing, the last days are
/// still free to cancel, and the day the trial ends is when the price is billed.
struct TrialStatement: View {
    let trialDays: Int
    let price: String

    var body: some View {
        StatementSection(title: "If you start today") {
            TrialLine(day: nil, value: "Nothing billed")
            TrialLine(day: max(1, trialDays - 2), value: "Still free to cancel")
            TrialLine(day: trialDays, value: "\(price) billed")
        }
    }
}
