import Foundation

/// Pages pushed from the dashboard.
enum DashboardRoute: Hashable {
    case metric(Metric)
    case category(GoalCategory)
    case trophies
}
