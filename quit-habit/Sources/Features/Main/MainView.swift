import SwiftUI

/// The app after onboarding: four tabs around a centre + button. Owns every full-screen flow, and shows
/// what was won once no flow is up.
struct MainView: View {
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var router = Router()
    @State private var tab: MainTab = .progress
    /// The tab that is leaving; the others are out of sight.
    @State private var lastTab: MainTab = .progress
    /// Tabs are built on their first visit and then kept, with their place in the page.
    @State private var visited: Set<MainTab> = [.progress]
    @State private var moment: Moment?

    var body: some View {
        ZStack {
            tabs
                .accessibilityHidden(isCovered)
                .environment(\.isInFront, !isCovered)
            if router.isOpen {
                FlowHost(path: router.path, isForward: router.isForward)
                    .zIndex(1)
                    .transition(CloudRise())
            }
            if let moment {
                CelebrationView(moment: moment, onClose: closeMoment)
                    .zIndex(2)
                    .transition(CloudRise(fromTop: true))
            }
        }
        .animation(Motion.reduced(router.isOpen ? Motion.rise : Motion.sink, reduceMotion: reduceMotion), value: router.isOpen)
        .animation(Motion.reduced(moment == nil ? Motion.sink : Motion.rise, reduceMotion: reduceMotion), value: moment)
        .background(Theme.background)
        .environment(router)
        .task(id: waitsForMoment) { await showMoment() }
        .sensoryFeedback(.selection, trigger: tab)
        .sensoryFeedback(.warning, trigger: router.pendingUndo) { _, new in new != nil }
        .sensoryFeedback(.impact(weight: .light), trigger: router.path) { old, new in new.count > old.count }
    }

    private var tabs: some View {
        // A real layout row, not a safe-area inset: pushed pages and their pinned buttons inside each
        // tab's NavigationStack then sit above the bar instead of under it.
        VStack(spacing: 0) {
            ZStack {
                ForEach(MainTab.allCases) { item in
                    if visited.contains(item) {
                        tabContent(item)
                            .modifier(TabPlace(place: place(of: item), isShown: item == tab || item == lastTab))
                            .environment(\.isInFront, item == tab && !isCovered)
                            .transition(.identity)
                    }
                }
            }
            if let undo = router.pendingUndo {
                UndoBar(undo: undo)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.xs)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            }
            MainTabBar(selection: tab, onSelect: select, onPlus: openActions)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .animation(Motion.reduced(Motion.fill, reduceMotion: reduceMotion), value: router.pendingUndo)
        .background { GoalWatcher() }
    }

    @ViewBuilder private func tabContent(_ item: MainTab) -> some View {
        switch item {
        case .progress: DashboardView()
        case .diary: DiaryView()
        case .circle: CircleView()
        case .explore: ExploreView()
        }
    }

    private var isCovered: Bool { router.isOpen || moment != nil }

    // MARK: Tabs

    /// -1 to the left of the open tab, 1 to the right of it.
    private func place(of item: MainTab) -> Int {
        (item.index - tab.index).signum()
    }

    private func select(_ item: MainTab) {
        guard item != tab else { return }
        // A new tab is built beside the screen first, so it slides in like the others.
        let isNew = visited.insert(item).inserted
        Task {
            if isNew { try? await Task.sleep(for: .milliseconds(30)) }
            lastTab = tab
            withAnimation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion)) { tab = item }
        }
    }

    private func openActions() {
        router.open(.actions)
    }

    // MARK: Moments

    /// True while something was won and nothing is in front of it.
    private var waitsForMoment: Bool { !celebrations.queue.isEmpty && !isCovered }

    /// Everything won by one action, or while the person was away, comes as one page.
    private func showMoment() async {
        guard waitsForMoment else { return }
        try? await Task.sleep(for: Motion.beforeMoment)
        guard !Task.isCancelled else { return }
        moment = celebrations.takeAll()
    }

    private func closeMoment() {
        moment = nil
    }
}
