import Foundation

/// The editable fields of a child, shared by onboarding and the Account child editor.
struct BabyFormState: Identifiable, Hashable {
    /// Stands in until a baby on the way has a name.
    static let unnamed = "Baby"

    var id = UUID()
    var name = ""
    var birthDate = Date.now
    var isBorn = true

    init() {}

    init(isBorn: Bool) {
        self.isBorn = isBorn
        fitDate()
    }

    init(baby: Baby) {
        id = baby.id
        name = baby.name
        birthDate = baby.birthDate
        isBorn = baby.isBorn
    }

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    /// A baby on the way may have no name yet.
    var isValid: Bool { !isBorn || !trimmedName.isEmpty }
    private var savedName: String { trimmedName.isEmpty ? Self.unnamed : trimmedName }

    /// Born babies can't have a birthday in the future; due dates are up to ten months ahead.
    var dateRange: ClosedRange<Date> {
        isBorn
            ? Date.now.addingTimeInterval(-86_400 * 365 * 6)...Date.now
            : Date.now.addingTimeInterval(-86_400 * 30)...Date.now.addingTimeInterval(86_400 * 300)
    }

    /// Keeps the date sensible for the arrival state: a birthday can't be in the future, and a
    /// new due date starts four weeks out instead of today. Always stays inside `dateRange`.
    mutating func fitDate() {
        if !isBorn, birthDate < Date.now.addingTimeInterval(86_400) {
            birthDate = Calendar.current.date(byAdding: .weekOfYear, value: 4, to: .now) ?? .now
        }
        birthDate = min(max(birthDate, dateRange.lowerBound), dateRange.upperBound)
    }

    func makeBaby() -> Baby {
        let baby = Baby(name: savedName, birthDate: birthDate, isBorn: isBorn)
        baby.id = id
        return baby
    }

    func apply(to baby: Baby) {
        baby.name = savedName
        baby.birthDate = birthDate
        baby.isBorn = isBorn
    }
}
