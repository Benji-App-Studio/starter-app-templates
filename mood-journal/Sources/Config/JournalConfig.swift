import Foundation

/// Four prompts per guided journal, answered one at a time.
enum JournalConfig {
    static let prompts: [JournalKind: [String]] = [
        .gratitude: [
            "Who has brightened your day?",
            "List 3 small joys that uplifted your spirits today.",
            "What is something your body let you do today?",
            "What are you looking forward to tomorrow?",
        ],
        .anxiety: [
            "What is making you feel uneasy right now?",
            "Where do you notice it in your body?",
            "What is one part of this you can control?",
            "What would you tell a friend who felt this way?",
        ],
        .worry: [
            "Identify today's top moment of distress.",
            "What story did you tell yourself about it?",
            "What can you let go of tonight?",
            "Name one thing that went better than you expected.",
        ],
    ]
    static let placeholder = "Start writing"
}
