import SwiftUI

/// The day number on a watercolour blot, heading each day in Transactions.
struct DayBadge: View {
    let day: Int
    let colorIndex: Int

    var body: some View {
        ZStack {
            Image(decorative: "WashBlot")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Theme.color(colorIndex).opacity(0.55))
            Text(day, format: .number)
                .font(Theme.Typeface.dayNumber)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(Theme.ink)
        }
        .frame(width: Theme.Size.badge, height: Theme.Size.badge)
        .accessibilityHidden(true)
    }
}
