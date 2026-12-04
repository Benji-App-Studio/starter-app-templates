import SwiftData
import SwiftUI

/// The Progress tab: one long scroll of today's check-in, the counter, goals, challenges and statistics.
struct DashboardView: View {
    @Environment(Router.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    DashboardTopBar()
                    CheckInSection()
                    SnapshotReader { math, snapshot in
                        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                            ProgressSection(math: math)
                            GoalsSection(snapshot: snapshot, hasQuit: math.hasQuit)
                        }
                    }
                    ChallengesSection()
                    StatsSection()
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DashboardRoute.self) { route in
                switch route {
                case .metric(let metric): MetricDetailView(metric: metric)
                case .category(let category): GoalCategoryView(category: category)
                case .trophies: TrophiesView()
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let undo = router.pendingUndo {
                    UndoBar(undo: undo)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.bottom, Theme.Spacing.xs)
                        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(Motion.reduced(Motion.reveal, reduceMotion: reduceMotion), value: router.pendingUndo)
            .sensoryFeedback(.warning, trigger: router.pendingUndo) { _, new in new != nil }
        }
    }
}
