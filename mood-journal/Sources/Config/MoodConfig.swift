import Foundation

/// The words, feelings and activities a mood card offers. Edit freely; ids are what is stored.
enum MoodConfig {
    /// Awful to great, as the slider reads them.
    static let words = ["Awful", "Bad", "Normal", "Good", "Happy"]
    static let lowEnd = "Unhappy"
    static let highEnd = "Happy"

    static let positiveFeelings = [
        "loved", "lively", "grateful", "relaxed", "proud", "witty", "calm", "energetic", "amused",
        "motivated", "empathetic", "decisive", "spirited", "hopeful", "inspired", "curious", "satisfied",
    ]
    static let negativeFeelings = [
        "devastated", "miserable", "awkward", "empty", "anxious", "frustrated", "overwhelmed", "scared",
        "lost", "angry", "lonely", "tired", "sad",
    ]
    /// A feeling the person writes themselves is kept this short so chips stay on one line.
    static let feelingLimit = 12

    static let activities: [Activity] = [
        Activity(id: "internet", title: "internet", symbol: "globe"),
        Activity(id: "love", title: "love", symbol: "heart.fill"),
        Activity(id: "friends", title: "friends", symbol: "person.2.fill"),
        Activity(id: "work", title: "work", symbol: "briefcase.fill"),
        Activity(id: "games", title: "games", symbol: "gamecontroller.fill"),
        Activity(id: "study", title: "study", symbol: "book.fill"),
        Activity(id: "cleaning", title: "cleaning", symbol: "sparkles"),
        Activity(id: "music", title: "music", symbol: "music.note"),
        Activity(id: "chatting", title: "chatting", symbol: "bubble.left.and.bubble.right.fill"),
        Activity(id: "pets", title: "pets", symbol: "pawprint.fill"),
        Activity(id: "eating", title: "eating", symbol: "fork.knife"),
        Activity(id: "sleep", title: "sleep", symbol: "bed.double.fill"),
        Activity(id: "shopping", title: "shopping", symbol: "cart.fill"),
        Activity(id: "movies", title: "movies", symbol: "film.fill"),
        Activity(id: "relaxation", title: "relaxation", symbol: "beach.umbrella.fill"),
        Activity(id: "family", title: "family", symbol: "house.fill"),
    ]
}
