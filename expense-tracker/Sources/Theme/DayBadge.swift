import SwiftUI

/// The number of a day on a drop of watercolour.
struct DayBadge: View {
    let day: Int

    var body: some View {
        ZStack {
            Image(decorative: "WashBlot")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Theme.color(day).opacity(0.5))
            Text(day, format: .number)
                .font(Theme.Typeface.dayNumber)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(Theme.ink)
        }
        .frame(width: Theme.Size.badge, height: Theme.Size.badge)
        .accessibilityHidden(true)
    }
}
