import Foundation

/// The sheets of the main screen. One at a time, so two never fight over the screen.
enum AppSheet: Identifiable {
    case log(LogRoute)
    case summary, activities, filters, addChild, plans, trialStarted
    case arrival(Baby), child(Baby), parent

    var id: String {
        switch self {
        case .log(let route): route.id
        case .summary: "summary"
        case .activities: "activities"
        case .filters: "filters"
        case .addChild: "addChild"
        case .plans: "plans"
        case .trialStarted: "trialStarted"
        case .arrival(let baby): "arrival.\(baby.id)"
        case .child(let baby): "child.\(baby.id)"
        case .parent: "parent"
        }
    }
}
