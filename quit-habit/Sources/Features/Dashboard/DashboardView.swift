import SwiftUI

/// The Progress tab: the counter in a living sky over the hills, and under it a sheet of cards with the
/// way to the next goal, today's check-in, the figures, goals, challenges and statistics.
struct DashboardView: View {
    /// True once the sheet has covered the sky, when the clock needs the page colour behind it.
    @State private var isPastSky = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: -Theme.Size.sceneOverlap) {
                    ProgressScene()
                    DashboardSheet()
                }
            }
            .scrollIndicators(.hidden)
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top > Theme.Size.sceneFold
            } action: { _, isPast in
                isPastSky = isPast
            }
            .overlay(alignment: .top) {
                Color.clear
                    .frame(height: 0)
                    .background(Theme.background.ignoresSafeArea(edges: .top))
                    .opacity(isPastSky ? 1 : 0)
                    .animation(Motion.quick, value: isPastSky)
            }
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DashboardRoute.self) { route in
                switch route {
                case .metric(let metric): MetricDetailView(metric: metric)
                case .category(let category): GoalCategoryView(category: category)
                case .trophies: TrophiesView()
                }
            }
        }
    }
}
