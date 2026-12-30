import SwiftUI

struct MainTabItem: View {
    let tab: MainTab
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: tab.symbol)
                    .font(.body.weight(.semibold))
                    .symbolVariant(isSelected ? .fill : .none)
                    // Symbols differ in height; one box for all keeps the labels on one line.
                    .frame(height: Theme.Size.tabIcon)
                Text(tab.title)
                    .font(Theme.Typeface.small)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.label)
                    .frame(minHeight: Theme.Size.tabLabel)
            }
            .foregroundStyle(isSelected ? Theme.accentInk : Theme.muted)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        // Like the system tab bar: capped size, and the large content viewer shows the label on a
        // long press at accessibility sizes.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityShowsLargeContentViewer {
            Label(tab.title, systemImage: tab.symbol)
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
