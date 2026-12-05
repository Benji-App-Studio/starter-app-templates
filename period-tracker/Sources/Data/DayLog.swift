import Foundation
import SwiftData

/// Everything logged for one calendar day. `day` is the start of the day and unique, so there is
/// at most one log per day. Period days are logs with `isPeriod` set.
@Model
final class DayLog {
    @Attribute(.unique) var day: Date
    var isPeriod: Bool = false
    /// 0 none, 1 light, 2 medium, 3 heavy, 4 very heavy.
    var flow: Int = 0
    var symptoms: [LoggedSymptom] = []
    var moods: [String] = []
    var sexLife: [String] = []
    var note: String = ""
    var waterGlasses: Int = 0
    var weightKg: Double?
    var temperatureC: Double?
    /// Ids of routines finished on this day.
    var workouts: [String] = []

    init(day: Date) {
        self.day = DayKey.of(day)
    }

    /// True when anything besides the period flag is logged.
    var hasDetails: Bool {
        flow > 0 || !symptoms.isEmpty || !moods.isEmpty || !sexLife.isEmpty || !note.isEmpty
            || waterGlasses > 0 || weightKg != nil || temperatureC != nil || !workouts.isEmpty
    }

    var isEmpty: Bool { !isPeriod && !hasDetails }

    func level(of symptomID: String) -> Int {
        symptoms.first { $0.id == symptomID }?.level ?? 0
    }

    /// Sets a symptom's intensity, 1–4. Setting the current level again, or 0, removes it.
    func setLevel(_ level: Int, for symptomID: String) {
        let current = self.level(of: symptomID)
        symptoms.removeAll { $0.id == symptomID }
        if level > 0, level != current {
            symptoms.append(LoggedSymptom(id: symptomID, level: level))
        }
    }

    func toggle(_ value: String, in keyPath: ReferenceWritableKeyPath<DayLog, [String]>) {
        if self[keyPath: keyPath].contains(value) {
            self[keyPath: keyPath].removeAll { $0 == value }
        } else {
            self[keyPath: keyPath].append(value)
        }
    }
}
