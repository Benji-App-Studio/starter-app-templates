import SwiftUI

/// One tab in the custom bar: symbol over a short label, filled and accented when selected.
struct TabButton: View {
    let title: String
    let symbol: String
    let tab: AppTab
    @Binding var selection: AppTab

    private var isSelected: Bool { selection == tab }

    var body: some View {
        Button {
            selection = tab
        } label: {
            VStack(spacing: Theme.Spacing.xxs / 2) {
                Image(systemName: symbol)
                    .symbolVariant(isSelected ? .fill : .none)
                    .font(Theme.Typeface.title3)
                    .frame(height: Theme.Size.icon)
                Text(title)
                    .font(Theme.Typeface.small.weight(.medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
