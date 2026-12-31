import SwiftUI

/// The top of a sheet: a round button on the left, the title in the middle, an action on the right.
/// The title stays centred on the sheet and gives way before the buttons do.
struct SheetHeader<Trailing: View>: View {
    let title: String
    let symbol: String
    let label: String
    let action: () -> Void
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button(action: action) {
                Image(systemName: symbol)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.headerButton, height: Theme.Size.headerButton)
                    .background(Theme.surface, in: .circle)
                    .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                    .contentShape(.circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(label)
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(title)
                .font(Theme.Typeface.cardTitle)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .layoutPriority(1)
                .accessibilityAddTraits(.isHeader)
            // Keeps its share of the row when there is nothing in it.
            ZStack { trailing }
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.sm)
        .background(Theme.background)
    }
}
