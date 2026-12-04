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
                Text(tab.title)
                    .font(Theme.Typeface.small)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.label)
            }
            .foregroundStyle(isSelected ? Theme.accentInk : Theme.muted)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
