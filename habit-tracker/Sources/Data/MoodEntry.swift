import Foundation
import SwiftData

/// One mood check-in from the floating smiley: how it felt, and why.
@Model
final class MoodEntry {
    var id: UUID
    var date: Date
    /// `Mood` raw value.
    var moodRaw: Int
    /// Feeling words picked as the reason ("Calm", "Anxious").
    var feelings: [String] = []
    /// What it was about ("Family", "Health").
    var impacts: [String] = []
    var note: String = ""

    init(mood: Mood, feelings: [String] = [], impacts: [String] = [], note: String = "", date: Date = .now) {
        id = UUID()
        self.date = date
        moodRaw = mood.rawValue
        self.feelings = feelings
        self.impacts = impacts
        self.note = note
    }

    var mood: Mood {
        Mood(rawValue: moodRaw) ?? .calm
    }

    var day: String {
        DayMath.dayKey(date)
    }
}
