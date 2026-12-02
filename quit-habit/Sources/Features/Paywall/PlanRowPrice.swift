import SwiftUI

struct PlanRowPrice: View {
    let price: String

    var body: some View {
        Text(price)
            .font(Theme.Typeface.figure)
            .foregroundStyle(Theme.ink)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(Theme.Scale.label)
    }
}
