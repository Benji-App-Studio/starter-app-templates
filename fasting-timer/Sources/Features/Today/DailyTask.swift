import Foundation

struct DailyTask: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let isDone: Bool
    let action: () -> Void
}
