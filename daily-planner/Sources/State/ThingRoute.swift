import Foundation

/// A thing that is open on its own page, the day it was opened from, and the tab it belongs to.
struct ThingRoute: Hashable {
    let task: PlannerTask
    let day: Date?
    let tab: AppTab
}
