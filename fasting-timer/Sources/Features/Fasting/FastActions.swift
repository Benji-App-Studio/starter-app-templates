import Foundation
import SwiftData

/// Writes that also keep the scheduled goal alert in step with the data.
enum FastActions {
    static func start(plan: FastingProtocol, at date: Date = .now, context: ModelContext, preferences: FastingPreferences) async {
        let fast = Fast(protocolID: plan.id, goalHours: plan.fastHours, startedAt: date)
        context.insert(fast)
        await syncGoalAlert(active: fast, preferences: preferences)
    }

    static func end(_ fast: Fast, at date: Date = .now) {
        fast.endedAt = date
        Reminders.cancelGoal()
    }

    /// The timer's plan picker: changes the preference and, mid-fast, moves the running goal.
    static func changePlan(to plan: FastingProtocol, active: Fast?, preferences: FastingPreferences) async {
        preferences.protocolID = plan.id
        guard let active else { return }
        active.protocolID = plan.id
        active.goalHours = plan.fastHours
        await syncGoalAlert(active: active, preferences: preferences)
    }

    /// Saves the editor's draft into a new or an existing fast.
    static func save(_ draft: FastDraft, into fast: Fast?, context: ModelContext, preferences: FastingPreferences) async {
        let plan = FastingProtocol.with(id: draft.protocolID)
        let target: Fast
        if let fast {
            target = fast
        } else {
            target = Fast(protocolID: plan.id, goalHours: plan.fastHours, startedAt: draft.startedAt)
            context.insert(target)
        }
        target.protocolID = plan.id
        target.goalHours = plan.fastHours
        target.startedAt = draft.startedAt
        target.endedAt = draft.endedAt
        if target.isRunning {
            await syncGoalAlert(active: target, preferences: preferences)
        }
    }

    static func delete(_ fast: Fast, context: ModelContext) {
        if fast.isRunning { Reminders.cancelGoal() }
        context.delete(fast)
    }

    /// Settings toggle. Returns the value that now applies (false when permission was refused).
    static func setGoalAlert(_ on: Bool, active: Fast?, preferences: FastingPreferences) async -> Bool {
        if on, await !Reminders.ensurePermission() { return false }
        preferences.endAlert = on
        await syncGoalAlert(active: active, preferences: preferences)
        return on
    }

    static func setStartReminder(_ on: Bool, preferences: FastingPreferences) async -> Bool {
        if on, await !Reminders.ensurePermission() { return false }
        preferences.startReminder = on
        if on {
            await Reminders.scheduleStart(hour: preferences.startHour, minute: preferences.startMinute)
        } else {
            Reminders.cancelStart()
        }
        return on
    }

    static func setStartTime(hour: Int, minute: Int, preferences: FastingPreferences) async {
        preferences.setStartTime(hour: hour, minute: minute)
        if preferences.startReminder {
            await Reminders.scheduleStart(hour: hour, minute: minute)
        }
    }

    /// Settings "Reset data": every fast, every preference, every scheduled notification.
    static func resetAll(context: ModelContext, preferences: FastingPreferences) {
        let fasts = (try? context.fetch(FetchDescriptor<Fast>())) ?? []
        for fast in fasts {
            context.delete(fast)
        }
        preferences.reset()
        Reminders.cancelGoal()
        Reminders.cancelStart()
    }

    private static func syncGoalAlert(active: Fast?, preferences: FastingPreferences) async {
        guard let active, active.isRunning, preferences.endAlert else {
            Reminders.cancelGoal()
            return
        }
        await Reminders.scheduleGoal(at: active.goalDate, goalHours: active.goalHours)
    }
}
