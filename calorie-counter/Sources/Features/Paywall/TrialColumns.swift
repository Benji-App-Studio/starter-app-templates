import SwiftUI

/// The free trial as three label columns: today, the last free day, the day it is billed.
struct TrialColumns: View {
    let days: Int
    let price: String

    var body: some View {
        HStack(spacing: 0) {
            TrialColumn(title: "Today", detail: "Full access")
            Rectangle().fill(Theme.hairline).frame(width: Theme.Rule.hair)
            TrialColumn(title: "Day \(max(days - 1, 1))", detail: "Last free day")
            Rectangle().fill(Theme.hairline).frame(width: Theme.Rule.hair)
            TrialColumn(title: "Day \(days)", detail: "\(price) billed")
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}
