import SwiftUI

/// The pages of the tabs, side by side, with the tab bar floating over them. A page is built when it is
/// first opened and keeps its place after that. The bar drops away while a deck or folder is open.
struct TabStrip: View {
    @Environment(Router.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The tab on screen; it follows `router.tab`.
    @State private var open = AppTab.home
    @State private var last: AppTab?
    @State private var visited: Set<AppTab> = [.home]

    private var showsBar: Bool {
        switch open {
        case .home: router.homePath.isEmpty
        case .library: router.libraryPath.isEmpty
        case .settings: true
        }
    }

    var body: some View {
        GeometryReader { proxy in
            // Over the home bar the tab bar sinks a little; without one it keeps clear of the edge.
            let lift: CGFloat = proxy.safeAreaInsets.bottom > 0 ? -Theme.Spacing.sm : Theme.Spacing.xs
            ZStack(alignment: .bottom) {
                ForEach(AppTab.allCases) { tab in
                    if visited.contains(tab) {
                        page(tab)
                            .modifier(TabPlace(place: (tab.rawValue - open.rawValue).signum(),
                                               isShown: tab == open || tab == last))
                            .transition(.identity)
                    }
                }
                .environment(\.tabBarRoom, Theme.Size.tabBar + lift + Theme.Spacing.md)
                .environment(\.pageSize, proxy.size)
                if showsBar {
                    TabBar(selection: open) { router.tab = $0 }
                        .padding(.bottom, lift)
                        .transition(Drawer())
                }
            }
            .animation(Motion.reduced(Motion.panelUp, reduceMotion: reduceMotion), value: showsBar)
        }
        .background(Theme.background)
        .onChange(of: router.tab) { Task { await slide() } }
        .haptic(.selection, trigger: router.tab)
    }

    @ViewBuilder
    private func page(_ tab: AppTab) -> some View {
        switch tab {
        case .home: HomeView()
        case .library: LibraryView()
        case .settings: SettingsView()
        }
    }

    private func slide() async {
        // A new page is built beside the screen first, so it comes in like the others.
        if visited.insert(router.tab).inserted { try? await Task.sleep(for: Motion.beforeNewTab) }
        guard router.tab != open else { return }
        last = open
        withAnimation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion)) { open = router.tab }
    }
}
