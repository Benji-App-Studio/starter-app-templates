import Foundation

/// A ready-made thing to pick instead of typing.
struct TaskIdea: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let symbol: String
    let duration: Int
    /// The time of day it belongs to, in minutes: dinner is not cooked at one.
    let around: Int
    var color: TaskColor

    static let common: [TaskIdea] = [
        TaskIdea(title: "Take a walk", symbol: "figure.walk", duration: 30, around: 1020, color: .sage),
        TaskIdea(title: "Write back to people", symbol: "envelope.fill", duration: 20, around: 600, color: .plum),
        TaskIdea(title: "Cook dinner", symbol: "frying.pan.fill", duration: 45, around: 1080, color: .apricot),
        TaskIdea(title: "Tidy one room", symbol: "sparkles", duration: 25, around: 1140, color: .teal),
        TaskIdea(title: "Buy food", symbol: "cart.fill", duration: 40, around: 1050, color: .butter),
        TaskIdea(title: "Work, no phone", symbol: "laptopcomputer", duration: 90, around: 540, color: .indigo),
        TaskIdea(title: "Call family", symbol: "phone.fill", duration: 20, around: 1170, color: .coral),
        TaskIdea(title: "Move my body", symbol: "dumbbell.fill", duration: 45, around: 1050, color: .teal),
        TaskIdea(title: "Read", symbol: "book.fill", duration: 30, around: 1290, color: .indigo),
    ]
}
