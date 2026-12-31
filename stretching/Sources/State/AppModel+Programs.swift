import Foundation

/// Starting a program, from its page or as the last step before the app.
extension AppModel {
    /// The program you can start today: the one picked for you, or the free one without Pro.
    var startProgram: StretchProgram {
        if let program = recommendedProgram, isUnlocked(program) { return program }
        return Catalog.programs.first(where: \.isFree) ?? Catalog.programs[0]
    }

    /// Makes it your program. iOS asks for permission here, and only when you chose a reminder.
    /// Returns false when you chose a reminder and iOS does not allow it.
    @discardableResult
    func join(_ program: StretchProgram, remind: Bool, at minutes: Int) async -> Bool {
        activeProgramID = program.id
        guard remind else {
            reminderOn = false
            return true
        }
        reminderMinutes = minutes
        reminderOn = await Reminders.requestPermission() == .granted
        return reminderOn
    }

    func sayNotificationsAreOff() {
        showToast("Notifications are off for \(AppConfig.name). You can allow them in Settings.")
    }
}
