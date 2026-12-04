import Foundation
import SwiftData

/// One mood card in the journal. A day can hold several (morning and evening, say).
@Model
final class CheckIn {
    var id: UUID = UUID()
    /// When the mood was felt; the date pill in the editor changes it.
    var date: Date = Date.now
    /// `Mood` raw value, 0 (awful) to 4 (great).
    var mood: Int = 2
    var note: String = ""
    var feelings: [String] = []
    /// `Activity` ids.
    var activities: [String] = []
    @Attribute(.externalStorage) var photo: Data?
    var createdAt: Date = Date.now

    init(date: Date, mood: Mood, note: String = "", feelings: [String] = [], activities: [String] = [], photo: Data? = nil) {
        self.date = date
        self.mood = mood.rawValue
        self.note = note
        self.feelings = feelings
        self.activities = activities
        self.photo = photo
    }

    @MainActor var moodValue: Mood { Mood(clamping: mood) }
}
