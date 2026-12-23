import Foundation

/// A ready-made task to pick instead of typing, in onboarding and the empty editor.
struct TaskSuggestion: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let symbol: String
    let duration: Int
    var color: TaskColor = .coral

    static let common: [TaskSuggestion] = [
        TaskSuggestion(title: "Answer Emails", symbol: "envelope.fill", duration: 15, color: .coral),
        TaskSuggestion(title: "Clean Up", symbol: "sparkles", duration: 30, color: .plum),
        TaskSuggestion(title: "Eat Lunch", symbol: "fork.knife", duration: 30, color: .apricot),
        TaskSuggestion(title: "Go for a walk", symbol: "figure.walk", duration: 60, color: .sage),
        TaskSuggestion(title: "Read a Book", symbol: "book.fill", duration: 30, color: .indigo),
        TaskSuggestion(title: "Go Shopping", symbol: "cart.fill", duration: 60, color: .butter),
        TaskSuggestion(title: "Workout", symbol: "dumbbell.fill", duration: 45, color: .teal),
        TaskSuggestion(title: "Call a Friend", symbol: "phone.fill", duration: 15, color: .coral),
    ]
}
