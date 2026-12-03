import Foundation

/// The reasons offered after a mood is picked: how it felt, and what it was about.
enum MoodConfig {
    static let feelings = [
        "Happy", "Grateful", "Excited", "Relaxed", "Proud", "Loved",
        "Bored", "Anxious", "Stressed", "Lonely", "Annoyed", "Worn out",
    ]
    static let impacts = [
        "Family", "Friends", "Work", "School", "Health", "Sleep",
        "Exercise", "Food", "Weather", "Money", "Hobbies", "Love",
    ]
    static let prompt = "How are you feeling?"
    static let reasonPrompt = "What made you feel this way?"
}
