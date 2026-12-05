import Foundation

struct Milestone: Identifiable, Hashable, Sendable {
    let id: String
    let months: Int
    let area: MilestoneArea
    let text: String
}
