import SwiftUI

/// The four tabs in one glass capsule. The lit field slides to the open tab.
struct TabBar: View {
    let selection: AppTab
    let onSelect: (AppTab) -> Void

    @Namespace private var field

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                let isSelected = tab == selection
                Button { onSelect(tab) } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.symbol)
                            .symbolVariant(isSelected ? .fill : .none)
                            .font(.system(size: 19, weight: .medium))
                            .frame(height: 24)
                        Text(tab.title)
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)
                    }
                    .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background {
                        if isSelected {
                            Capsule()
                                .fill(Theme.accent.opacity(0.13))
                                .matchedGeometryEffect(id: "field", in: field)
                                .transition(.identity)
                        }
                    }
                    .contentShape(.capsule)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
            }
        }
        .padding(Theme.Spacing.xxs)
        .frame(height: Theme.Size.tabBar)
        .glassEffect(.regular, in: .capsule)
        .padding(.horizontal, Theme.Spacing.gutter)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }
}
