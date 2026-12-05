import Foundation

/// Screens pushed from the Activity dashboard.
enum ActivityDestination: Hashable {
    case growth(GrowthMetric)
    case milestones
    case health(LogKind)
    case trial
    case reminders
}
