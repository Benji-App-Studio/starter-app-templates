import Foundation

/// Keys of the onboarding answers in `AppModel.answers`. Lists are stored comma-separated, numbers as
/// plain text (kg, cm, minutes). Onboarding writes them; every tab reads them through `Profile`.
enum ProfileKey {
    static let name = "name"
    static let experience = "experience"
    static let goal = "goal"
    static let attribution = "attribution"
    static let otherApps = "otherApps"
    static let sex = "sex"
    static let age = "age"
    static let heightCm = "heightCm"
    static let weightKg = "weightKg"
    static let avatar = "avatar"
    static let targetKg = "targetKg"
    static let paceWeeks = "paceWeeks"
    static let blockers = "blockers"
    static let diet = "diet"
    static let location = "location"
    static let equipment = "equipment"
    static let lastMuscles = "lastMuscles"
    static let durationMinutes = "durationMinutes"
    /// "1"…"7".
    static let daysPerWeek = "daysPerWeek"
    /// Weekday numbers, 1 = Sunday … 7 = Saturday, when the user picked specific days.
    static let specificDays = "specificDays"
    /// Minutes after midnight for the workout preview reminder.
    static let reminderMinutes = "reminderMinutes"
}
