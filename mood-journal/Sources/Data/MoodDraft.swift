import Foundation

/// The mood card while it is being written. Comparing it with the draft the card opened with tells
/// whether closing would lose something.
struct MoodDraft: Equatable {
    var date = Date.now
    var level = Mood.okay.rawValue
    var note = ""
    var feelings: [String] = []
    var activities: [String] = []
    var photo: Data?

    var mood: Mood { Mood(clamping: level) }
    var cleanNote: String { note.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Anything more than a face and a time, which one tap brings back.
    var hasDetails: Bool {
        !cleanNote.isEmpty || !feelings.isEmpty || !activities.isEmpty || photo != nil
    }
}

extension MoodDraft {
    init(_ checkIn: CheckIn) {
        self.init(date: checkIn.date, level: checkIn.mood, note: checkIn.note, feelings: checkIn.feelings,
                  activities: checkIn.activities, photo: checkIn.photo)
    }

    func write(to checkIn: CheckIn) {
        checkIn.date = date
        checkIn.mood = mood.rawValue
        checkIn.note = cleanNote
        checkIn.feelings = feelings
        checkIn.activities = activities
        checkIn.photo = photo
    }
}
