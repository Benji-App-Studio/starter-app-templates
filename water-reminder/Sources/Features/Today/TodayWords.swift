import SwiftUI

/// A large amount with a line above and two below. Today and the last pages of the first start use it.
struct TodayWords: View {
    let title: String
    let ml: Int
    let under: String
    let unit: VolumeUnit
    let note: String
    @Environment(\.isUnderWater) private var isUnderWater

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(Theme.Typeface.heading)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(Volume.value(ml, in: unit).formatted())
                    .font(Theme.Typeface.amount)
                    .contentTransition(.numericText(value: Double(ml)))
                Text(unit.symbol)
                    .font(Theme.Typeface.title)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            Text(under)
                .font(Theme.Typeface.heading)
            Text(note)
                .font(Theme.Typeface.note)
                .foregroundStyle(isUnderWater ? .white : Theme.secondary)
                .lineLimit(2, reservesSpace: true)
                .padding(.top, Theme.Spacing.xxs)
        }
        .foregroundStyle(isUnderWater ? .white : Theme.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
