import SwiftData
import SwiftUI

/// The app after onboarding: four tabs around a centre + button. Owns every full-screen flow and
/// shows queued trophies and goals whenever no flow is up.
struct MainView: View {
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tab: MainTab = .progress
    @State private var router = Router()
    @State private var celebration: Celebration?

    var body: some View {
        ZStack {
            ForEach(MainTab.allCases) { item in
                tabContent(item)
                    .opacity(tab == item ? 1 : 0)
                    .allowsHitTesting(tab == item)
                    .accessibilityHidden(tab != item)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            MainTabBar(selection: $tab, onPlus: openActions)
        }
        .background(Theme.background)
        .background { GoalWatcher() }
        .environment(router)
        .fullScreenCover(item: $router.sheet, onDismiss: showNextCelebration) { sheet in
            MainSheetView(sheet: sheet)
                .environment(router)
        }
        .background {
            Color.clear
                .fullScreenCover(item: $celebration, onDismiss: showNextCelebration) { item in
                    CelebrationView(celebration: item, onClose: closeCelebration)
                }
        }
        .onChange(of: celebrations.queue) { showNextCelebration() }
        .onAppear(perform: showNextCelebration)
        .animation(Motion.reduced(Motion.quick, reduceMotion: reduceMotion), value: tab)
        .sensoryFeedback(.selection, trigger: tab)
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
