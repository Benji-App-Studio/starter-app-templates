import Foundation

/// Pages pushed over the tabs.
enum Page: Hashable {
    case growth(GrowthMetric)
    case milestones
    case health(LogKind)
    case metric(TrendMetric)
    case guide(Guide)
    case trial
    case reminders
    case settings, subscription, help, advanced
}
