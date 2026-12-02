import SwiftUI

/// The free trial as three label columns: today, the last free day, the day it is billed.
/// At accessibility text sizes the columns become three ruled lines.
struct TrialColumns: View {
    let days: Int
    let price: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let isStacked = dynamicTypeSize.isAccessibilitySize
        let layout = isStacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: 0))
        layout {
            TrialColumn(title: "Today", detail: "Full access")
            TrialDivider(isStacked: isStacked)
            TrialColumn(title: "Day \(max(days - 1, 1))", detail: "Last free day")
            TrialDivider(isStacked: isStacked)
            TrialColumn(title: "Day \(days)", detail: "\(price) billed")
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}
