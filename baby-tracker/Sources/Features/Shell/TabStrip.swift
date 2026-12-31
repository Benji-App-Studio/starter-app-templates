import SwiftUI

/// The pages of the tabs side by side under one header. A page is built when it is first opened and keeps
/// its place after that.
struct TabStrip: View {
    let profile: Profile
    let babies: [Baby]
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The tab on screen; it follows `navigator.tab`.
    @State private var open = AppTab.activity
    @State private var last: AppTab?
    @State private var visited: Set<AppTab> = [.activity]

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                PageHeader(tab: open, profile: profile, babies: babies)
                    .zIndex(1)
                ZStack(alignment: .bottom) {
                    ForEach(AppTab.allCases) { tab in
                        if visited.contains(tab) {
                            page(tab)
                                .contentMargins(.top, Theme.Spacing.sm, for: .scrollContent)
                                .contentMargins(.bottom, Theme.Size.tabBar + Theme.Spacing.xl, for: .scrollContent)
                                .modifier(TabPlace(place: (tab.rawValue - open.rawValue).signum(), isShown: tab == open || tab == last))
                                .transition(.identity)
                        }
                    }
                    TabBarGround()
                    VStack(spacing: Theme.Spacing.sm) {
                        PillNoteBar()
                        TabBar(selection: open) { navigator.tab = $0 }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, proxy.safeAreaInsets.bottom > 0 ? -Theme.Spacing.sm : Theme.Spacing.xs)
                }
                .overlay(alignment: .top) { PageEdge() }
            }
            .background(Theme.background)
        }
        .ignoresSafeArea(.keyboard)
        .onChange(of: navigator.tab) { Task { await slide() } }
        .sensoryFeedback(.selection, trigger: navigator.tab)
    }

    @ViewBuilder
    private func page(_ tab: AppTab) -> some View {
        switch tab {
        case .activity: ActivityView(profile: profile)
        case .history: HistoryView(profile: profile)
        case .trends: TrendsView(profile: profile)
        case .guides: GuidesView()
        case .account: AccountView()
        }
    }

    private func slide() async {
        // A new page is built beside the screen first, so it comes in like the others.
        if visited.insert(navigator.tab).inserted { try? await Task.sleep(for: Motion.beforeNewTab) }
        guard navigator.tab != open else { return }
        last = open
        withAnimation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion)) { open = navigator.tab }
    }
}
