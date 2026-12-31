import SwiftUI

/// The five tabs in one glass capsule that floats over the page. The lit field slides to the open tab.
struct TabBar: View {
    let selection: AppTab
    let select: (AppTab) -> Void
    @Namespace private var field

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                let isOn = tab == selection
                Button { select(tab) } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.symbol)
                            .symbolVariant(isOn ? .fill : .none)
                            .font(.system(size: 19, weight: .medium))
                            .frame(height: 23)
                        Text(tab.title)
                            .font(.caption2.weight(.medium))
                            .lineLimit(1)
                    }
                    .foregroundStyle(isOn ? Theme.accent : Theme.ink)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background {
                        if isOn {
                            Capsule()
                                .fill(Theme.accent.opacity(0.14))
                                .matchedGeometryEffect(id: "field", in: field)
                                .transition(.identity)
                        }
                    }
                    .contentShape(.capsule)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isOn ? .isSelected : [])
                .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
            }
        }
        .padding(Theme.Spacing.xxs)
        .frame(height: Theme.Size.tabBar)
        .glassEffect(.regular, in: .capsule)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }
}
