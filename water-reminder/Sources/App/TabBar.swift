import SwiftUI

enum Tab: String, CaseIterable, Identifiable {
    case today, days, friends, me

    var id: String { rawValue }
    /// Its place in the bar, from the left.
    var place: Int { Self.allCases.firstIndex(of: self) ?? 0 }
    var title: String {
        switch self {
        case .today: "Today"
        case .days: "Days"
        case .friends: "Friends"
        case .me: "Me"
        }
    }
    var symbol: String {
        switch self {
        case .today: "drop.fill"
        case .days: "calendar"
        case .friends: "pawprint.fill"
        case .me: "person.fill"
        }
    }
}

/// The four places, floating on the water.
struct TabBar: View {
    let tab: Tab
    let onTab: (Tab) -> Void
    @Namespace private var space

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases) { item in
                Button { onTab(item) } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.symbol).font(.system(size: 18, weight: .semibold)).frame(height: 22)
                        Text(item.title).font(.caption2.weight(.bold))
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
        .background(Theme.card, in: .capsule)
        .animation(Motion.quick, value: tab)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}
