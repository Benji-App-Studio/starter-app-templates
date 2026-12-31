import SwiftUI

/// The three tabs in one glass capsule. The lit field slides to the open tab.
struct TabBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let selection: AppTab
    let onSelect: (AppTab) -> Void

    @Namespace private var field

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                let isSelected = tab == selection
                Button {
                    onSelect(tab)
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 18, weight: .semibold))
                            .frame(height: 23)
                        Text(tab.title)
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)
                    }
                    .foregroundStyle(isSelected ? Theme.accent : Theme.secondary)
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
                .accessibilityShowsLargeContentViewer {
                    Label(tab.title, systemImage: tab.symbol)
                }
            }
        }
        .padding(Theme.Spacing.xxs)
        .frame(width: 292, height: Theme.Size.tabBar)
        // Large text behind clear glass would mix with the names of the tabs.
        .background(typeSize.isAccessibilitySize ? Theme.surface : .clear, in: .capsule)
        .glassEffect(.regular, in: .capsule)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }
}
