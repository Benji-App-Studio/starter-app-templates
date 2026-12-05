import Foundation

/// The editable fields of a child, shared by onboarding and the Account child editor.
struct BabyFormState: Identifiable, Hashable {
    var id = UUID()
    var name = ""
    var birthDate = Date.now
    var isBorn = true
    var sex: BabySex = .none
    var isFirst = true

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
        sex = baby.sex
        isFirst = baby.isFirst
    }

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    var isValid: Bool { !trimmedName.isEmpty }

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
        let baby = Baby(name: trimmedName, birthDate: birthDate, isBorn: isBorn, sex: sex, isFirst: isFirst)
        baby.id = id
        return baby
    }

    func apply(to baby: Baby) {
        baby.name = trimmedName
        baby.birthDate = birthDate
        baby.isBorn = isBorn
        baby.sex = sex
        baby.isFirst = isFirst
    }
}
