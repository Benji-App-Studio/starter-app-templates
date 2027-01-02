import SwiftUI

/// The four places, on one piece of glass that floats over the page.
struct TabBar: View {
    let tab: AppTab
    let onTab: (AppTab) -> Void
    @Namespace private var space
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { item in
                Button { onTab(item) } label: {
                    VStack(spacing: 2) {
                        Image(systemName: item.symbol).font(.system(size: 18, weight: .semibold)).frame(height: 23)
                        Text(item.title).font(Theme.Typeface.mark).lineLimit(1).minimumScaleFactor(0.85).padding(.horizontal, 5)
                    }
                    .foregroundStyle(tab == item ? Theme.onAccent : Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tabBar - 10)
                    .contentShape(.capsule)
                }
                .buttonStyle(SinkStyle())
                .accessibilityAddTraits(tab == item ? [.isSelected, .isButton] : .isButton)
                .matchedGeometryEffect(id: item, in: space, isSource: true)
            }
        }
        .background { Capsule().fill(Theme.accent).matchedGeometryEffect(id: tab, in: space, isSource: false) }
        .padding(5)
        .glassEffect(.regular.tint(Theme.card.opacity(scheme == .dark ? 0.92 : 0.78)), in: .capsule)
        .shadow(color: .black.opacity(0.16), radius: 14, y: 5)
        .animation(Motion.slide, value: tab)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .sensoryFeedback(.selection, trigger: tab)
    }
}
