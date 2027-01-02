import Foundation
import SwiftData

/// Everything written for one day. There is one log for a day at most.
@Model
final class DayLog {
    /// Noon GMT of the day, see `Day.stamp`. Read `date`.
    @Attribute(.unique) var day: Date
    var isPeriod: Bool = false
    /// 0 not said, 1 light, 2 medium, 3 heavy, 4 very heavy. Without `isPeriod` it is bleeding while pregnant.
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

    init(_ day: Day) { self.day = day.stamp }

    var date: Day { Day(stamp: day) }

    /// True when there is anything besides the bleeding.
    var hasDetails: Bool {
        !symptoms.isEmpty || !moods.isEmpty || !sexLife.isEmpty || !note.isEmpty || waterGlasses > 0 || weightKg != nil || temperatureC != nil || !workouts.isEmpty
    }
    var isEmpty: Bool { !isPeriod && flow == 0 && !hasDetails }

    func level(of symptom: String) -> Int { symptoms.first { $0.id == symptom }?.level ?? 0 }

    /// 1 to 4, or 0 to take it away.
    func setLevel(_ level: Int, for symptom: String) {
        var all = symptoms.filter { $0.id != symptom }
        if level > 0 { all.append(LoggedSymptom(id: symptom, level: min(4, level))) }
        symptoms = all
    }

    func toggle(_ value: String, in path: ReferenceWritableKeyPath<DayLog, [String]>) {
        if self[keyPath: path].contains(value) { self[keyPath: path].removeAll { $0 == value } } else { self[keyPath: path].append(value) }
    }
}
