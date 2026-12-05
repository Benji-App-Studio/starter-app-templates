import Foundation

/// A ready-made task to pick instead of typing, in onboarding and the empty editor.
struct TaskSuggestion: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let symbol: String
    let duration: Int

    static let common: [TaskSuggestion] = [
        TaskSuggestion(title: "Answer Emails", symbol: "envelope.fill", duration: 15),
        TaskSuggestion(title: "Clean Up", symbol: "sparkles", duration: 30),
        TaskSuggestion(title: "Eat Lunch", symbol: "fork.knife", duration: 30),
        TaskSuggestion(title: "Go for a walk", symbol: "figure.walk", duration: 60),
        TaskSuggestion(title: "Read a Book", symbol: "book.fill", duration: 30),
        TaskSuggestion(title: "Go Shopping", symbol: "cart.fill", duration: 60),
        TaskSuggestion(title: "Workout", symbol: "dumbbell.fill", duration: 45),
        TaskSuggestion(title: "Call a Friend", symbol: "phone.fill", duration: 15),
    ]
}
