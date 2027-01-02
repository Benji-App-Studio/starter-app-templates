import SwiftUI

/// The four places, on one card that floats over the page.
struct TabBar: View {
    let tab: AppTab
    let onTab: (AppTab) -> Void
    @Namespace private var space

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { item in
                Button { onTab(item) } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.symbol).font(.system(size: 18, weight: .semibold)).frame(height: 22)
                        Text(item.title).font(Theme.Typeface.mark)
                    }
                    .foregroundStyle(tab == item ? Theme.onAccent : Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tabBar - 10)
                    .contentShape(.capsule)
                }
                .buttonStyle(SinkStyle())
                .accessibilityAddTraits(tab == item ? [.isSelected, .isButton] : .isButton)
                .matchedGeometryEffect(id: item, in: space, isSource: true)
            }
        }
        .background {
            Capsule().fill(Theme.accent).matchedGeometryEffect(id: tab, in: space, isSource: false)
        }
        .padding(5)
        .background(Theme.float, in: .capsule)
        .shadow(color: .black.opacity(0.14), radius: 14, y: 5)
        .animation(Motion.quick, value: tab)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .sensoryFeedback(.selection, trigger: tab)
    }
}
