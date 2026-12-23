import SwiftUI

/// The bottom bar: Home, Discover, the raised log button, Records, Reports. A glass capsule that
/// floats over the content, with the log button breaking out of the top edge.
struct TabBar: View {
    @Binding var selection: AppTab
    let onLog: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            TabButton(title: "Home", symbol: "house", tab: .home, selection: $selection)
            TabButton(title: "Discover", symbol: "safari", tab: .discover, selection: $selection)
            LogButton(action: onLog)
                .frame(maxWidth: .infinity)
            TabButton(title: "Records", symbol: "calendar", tab: .records, selection: $selection)
            TabButton(title: "Reports", symbol: "chart.bar.xaxis", tab: .reports, selection: $selection)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .frame(height: Theme.Size.tabBar)
        .glassEffect(.regular, in: .capsule)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xxs)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
