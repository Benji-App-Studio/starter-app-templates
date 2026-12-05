import Foundation
import SwiftData

/// A child (or a baby on the way). The family can add as many as they like.
@Model
final class Baby {
    var id: UUID = UUID()
    var name: String = ""
    /// Birthdate, or the due date while `isBorn` is false.
    var birthDate: Date = Date.now
    var isBorn: Bool = true
    var sexRaw: String = BabySex.none.rawValue
    var isFirst: Bool = true
    var createdAt: Date = Date.now

    init(name: String, birthDate: Date, isBorn: Bool, sex: BabySex, isFirst: Bool) {
        self.name = name
        self.birthDate = birthDate
        self.isBorn = isBorn
        self.sexRaw = sex.rawValue
        self.isFirst = isFirst
    }

    var sex: BabySex {
        get { BabySex(rawValue: sexRaw) ?? .none }
        set { sexRaw = newValue.rawValue }
    }

    var initial: String { name.first.map { String($0).uppercased() } ?? "B" }
}
