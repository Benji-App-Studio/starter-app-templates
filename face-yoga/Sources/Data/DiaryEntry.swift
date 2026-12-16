import Foundation
import SwiftData

/// One day of the skin diary. There is at most one per calendar day.
@Model
final class DiaryEntry {
    /// Start of the day.
    var day: Date
    var skin: String?
    /// Concern ids with a severity index (0 mild – 2 severe), e.g. "acne:1,dryness:0".
    var concernsRaw: String
    var sleep: String?
    var routineRaw: String
    var otherRaw: String
    var note: String
    /// File name in `SelfieStore`, if a progress photo was taken that day.
    var selfieFile: String?
    /// True once the form was saved (a photo alone does not count as a diary log).
    var isLogged: Bool

    init(day: Date) {
        self.day = Calendar.current.startOfDay(for: day)
        concernsRaw = ""
        routineRaw = ""
        otherRaw = ""
        note = ""
        isLogged = false
    }

    var concerns: [String: Int] {
        get {
            var result: [String: Int] = [:]
            for part in concernsRaw.split(separator: ",") {
                let pair = part.split(separator: ":")
                if let id = pair.first { result[String(id)] = pair.count > 1 ? Int(pair[1]) ?? 0 : 0 }
            }
            return result
        }
        set {
            concernsRaw = DiaryConfig.concerns.map(\.id).compactMap { id in newValue[id].map { "\(id):\($0)" } }.joined(separator: ",")
        }
    }

    var routine: Set<String> {
        get { Set(routineRaw.split(separator: ",").map(String.init)) }
        set { routineRaw = DiaryConfig.routine.map(\.id).filter(newValue.contains).joined(separator: ",") }
    }

    var other: Set<String> {
        get { Set(otherRaw.split(separator: ",").map(String.init)) }
        set { otherRaw = DiaryConfig.other.map(\.id).filter(newValue.contains).joined(separator: ",") }
    }

    /// The chips to show on Today: skin, concerns (with their severity on a second line), sleep,
    /// routine, other, in form order.
    var chosenOptions: [DiaryOption] {
        let ids = [skin].compactMap { $0 } + DiaryConfig.concerns.map(\.id).filter { concerns[$0] != nil }
            + [sleep].compactMap { $0 } + DiaryConfig.routine.map(\.id).filter(routine.contains)
            + DiaryConfig.other.map(\.id).filter(other.contains)
        return ids.compactMap(DiaryConfig.option).map { option in
            guard let level = concerns[option.id], DiaryConfig.severity.indices.contains(level) else { return option }
            return DiaryOption(id: option.id, title: "\(option.title)\n\(DiaryConfig.severity[level])", symbol: option.symbol, icon: option.icon, tint: option.tint)
        }
    }
}
