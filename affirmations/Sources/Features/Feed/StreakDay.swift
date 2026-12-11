import Foundation

struct StreakDay: Identifiable, Hashable {
    var id: String { label }
    let label: String
    let isDone: Bool
    let isToday: Bool
}
