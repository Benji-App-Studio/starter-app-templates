import SwiftUI

/// The pages of the four tabs side by side, with the tab bar and the sound's mini player floating over
/// them. A page is built when it is first opened and keeps its place after that.
struct TabStrip: View {
    @Environment(AppModel.self) private var model
    @Environment(SoundPlayer.self) private var sounds
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The tab on screen; it follows `model.tab`.
    @State private var open = AppTab.plan
    @State private var last: AppTab?
    @State private var visited: Set<AppTab> = [.plan]

    private var isPushed: Bool { model.pushedPages > 0 }

    var body: some View {
        GeometryReader { proxy in
            // Over the home bar the tab bar sinks a little; without one it keeps clear of the edge.
            let lift: CGFloat = proxy.safeAreaInsets.bottom > 0 ? -Theme.Spacing.sm : Theme.Spacing.xs
            let player = sounds.current == nil ? 0 : Theme.Size.miniPlayer + Theme.Spacing.xs
            ZStack(alignment: .bottom) {
                Theme.background.ignoresSafeArea()
                ForEach(AppTab.allCases) { tab in
                    if visited.contains(tab) {
                        page(tab)
                            .modifier(TabPlace(place: (tab.rawValue - open.rawValue).signum(),
                                               isShown: tab == open || tab == last))
                            .environment(\.pageIsOpen, tab == open || tab == last)
                            .transition(.identity)
                    }
                }
                .environment(\.tabBarRoom, Theme.Size.tabBar + lift + Theme.Spacing.xs + player)
                .environment(\.miniPlayerRoom, player)
                VStack(spacing: Theme.Spacing.xs) {
                    if sounds.current != nil {
                        MiniPlayer()
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .transition(Drawer())
                    }
                    if !isPushed {
                        TabBar(selection: model.tab) { model.tab = $0 }
                            .padding(.bottom, lift)
                            .transition(Drawer())
                    }
                }
            }
            .animation(Motion.reduced(Motion.drawer, reduceMotion: reduceMotion), value: isPushed)
            .animation(Motion.reduced(Motion.drawer, reduceMotion: reduceMotion), value: sounds.current)
        }
        // The bars stay under the keyboard.
        .ignoresSafeArea(.keyboard)
        .onChange(of: model.tab) { Task { await slide() } }
        .sensoryFeedback(.selection, trigger: model.tab)
    }

    @ViewBuilder
    private func page(_ tab: AppTab) -> some View {
        switch tab {
        case .plan: PlanView()
        case .explore: ExploreView()
        case .wellbeing: WellbeingView()
        case .walks: WalksView()
        }
    }

    private func slide() async {
        // A new page is built beside the screen first, so it comes in like the others.
        if visited.insert(model.tab).inserted { try? await Task.sleep(for: Motion.beforeNewTab) }
        guard model.tab != open else { return }
        last = open
        let next = model.tab
        withAnimation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion)) {
            open = next
        } completion: {
            if open == next { last = nil }
        }
    }
}
