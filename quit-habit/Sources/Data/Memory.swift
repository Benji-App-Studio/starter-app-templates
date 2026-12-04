import Foundation
import SwiftData

/// "I write a memory": a dated note for the Diary.
@Model
final class Memory {
    var date: Date
    var text: String
    var mood: String?

    init(date: Date = .now, text: String, mood: String?) {
        self.date = date
        self.text = text
        self.mood = mood
    }

    var moodValue: CravingMood? { mood.flatMap(CravingMood.init(rawValue:)) }
}
