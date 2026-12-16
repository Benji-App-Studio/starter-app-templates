import SwiftData
import SwiftUI

/// The app after onboarding: four tabs around a centre + button. Owns every full-screen flow and
/// shows queued trophies and goals whenever no flow is up.
struct MainView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tab: MainTab = .progress
    @State private var router = Router()
    @State private var celebration: Celebration?

    var body: some View {
        // A real layout row, not a safe-area inset: pushed pages and their pinned buttons inside each
        // tab's NavigationStack then sit above the bar instead of under it.
        VStack(spacing: 0) {
            tabContent(tab)
                .id(tab)
                .transition(.opacity)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            if let undo = router.pendingUndo {
                UndoBar(undo: undo)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.xs)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            }
            MainTabBar(selection: $tab, onPlus: openActions)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .animation(Motion.reduced(Motion.reveal, reduceMotion: reduceMotion), value: router.pendingUndo)
        .background(Theme.background)
        .background { GoalWatcher() }
        .environment(router)
        .fullScreenCover(item: $router.sheet, onDismiss: showNextCelebration) { sheet in
            MainSheetView(sheet: sheet)
                .environment(router)
                .appColorScheme(presenterScheme: colorScheme)
        }
        .background {
            Color.clear
                .fullScreenCover(item: $celebration, onDismiss: showNextCelebration) { item in
                    CelebrationView(celebration: item, onClose: closeCelebration)
                        .appColorScheme(presenterScheme: colorScheme)
                }
        }
        .onChange(of: celebrations.queue) { showNextCelebration() }
        .onAppear(perform: showNextCelebration)
        .animation(Motion.reduced(Motion.quick, reduceMotion: reduceMotion), value: tab)
        .sensoryFeedback(.selection, trigger: tab)
        .sensoryFeedback(.warning, trigger: router.pendingUndo) { _, new in new != nil }
        .sensoryFeedback(.impact(weight: .light), trigger: router.sheet) { _, new in new != nil }
    }

    @ViewBuilder private func tabContent(_ item: MainTab) -> some View {
        switch item {
        case .progress: DashboardView()
        case .diary: DiaryView()
        case .circle: CircleView()
        case .explore: ExploreView()
        }
    }

    private func openActions() {
        router.open(.actions)
    }

    private func showNextCelebration() {
        guard router.sheet == nil, celebration == nil else { return }
        celebration = celebrations.popFirst()
    }

    private func closeCelebration() {
        celebration = nil
    }
}
