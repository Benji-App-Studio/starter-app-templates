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
    /// Asked by earlier versions. Kept so an update does not drop what a family filled in.
    var sexRaw: String = "none"
    var isFirst: Bool = true
    var createdAt: Date = Date.now

    init(name: String, birthDate: Date, isBorn: Bool) {
        self.name = name
        self.birthDate = birthDate
        self.isBorn = isBorn
    }

    var initial: String { name.first.map { String($0).uppercased() } ?? "B" }
}
