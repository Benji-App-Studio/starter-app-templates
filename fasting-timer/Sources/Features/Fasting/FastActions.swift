import Foundation
import SwiftData

/// Writes that also keep the scheduled goal alert in step with the data.
enum FastActions {
    static func start(plan: FastingProtocol, at date: Date = .now, context: ModelContext, preferences: FastingPreferences) async {
        let fast = Fast(protocolID: plan.id, goalHours: plan.fastHours, startedAt: date)
        context.insert(fast)
        preferences.hasStartedFast = true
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

    /// Saves the editor's draft into a new or an existing fast. False when the store refused the write.
    static func save(_ draft: FastDraft, into fast: Fast?, context: ModelContext, preferences: FastingPreferences) async -> Bool {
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
        return persist(context)
    }

    /// Deletes a fast and returns a copy Undo can put back, or nil when the store refused.
    static func delete(_ fast: Fast, context: ModelContext) -> DeletedFast? {
        let copy = DeletedFast(fast)
        if fast.isRunning { Reminders.cancelGoal() }
        context.delete(fast)
        return persist(context) ? copy : nil
    }

    /// Undo for a delete. A running fast only comes back when no other fast has started since.
    static func restore(_ deleted: DeletedFast, context: ModelContext, preferences: FastingPreferences) async {
        if deleted.endedAt == nil {
            let running = (try? context.fetchCount(FetchDescriptor<Fast>(predicate: #Predicate { $0.endedAt == nil }))) ?? 0
            guard running == 0 else { return }
        }
        let fast = deleted.restored()
        context.insert(fast)
        if fast.isRunning {
            await syncGoalAlert(active: fast, preferences: preferences)
        }
        _ = persist(context)
    }

    /// Turns the goal alert on or off. Never asks iOS: returns false when turning on needs
    /// permission first, and the caller opens the pre-prompt.
    static func setGoalAlert(_ on: Bool, active: Fast?, preferences: FastingPreferences) async -> Bool {
        if on, await Reminders.currentPermission() != .granted { return false }
        preferences.endAlert = on
        await syncGoalAlert(active: active, preferences: preferences)
        return on
    }

    /// Same contract as `setGoalAlert`.
    static func setStartReminder(_ on: Bool, preferences: FastingPreferences) async -> Bool {
        if on, await Reminders.currentPermission() != .granted { return false }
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
        for weight in (try? context.fetch(FetchDescriptor<WeightEntry>())) ?? [] { context.delete(weight) }
        for meal in (try? context.fetch(FetchDescriptor<MealEntry>())) ?? [] { context.delete(meal) }
        for log in (try? context.fetch(FetchDescriptor<DayLog>())) ?? [] { context.delete(log) }
        try? context.save()
        preferences.reset()
        Reminders.cancelGoal()
        Reminders.cancelStart()
    }

    @discardableResult
    static func turnOn(_ kind: ReminderKind, active: Fast?, preferences: FastingPreferences) async -> Bool {
        switch kind {
        case .goalAlert: await setGoalAlert(true, active: active, preferences: preferences)
        case .startReminder: await setStartReminder(true, preferences: preferences)
        }
    }

    private static func persist(_ context: ModelContext) -> Bool {
        do {
            try context.save()
            return true
        } catch {
            // Put the store back as it was, so what the screen shows matches what is saved.
            context.rollback()
            return false
        }
    }

    private static func syncGoalAlert(active: Fast?, preferences: FastingPreferences) async {
        guard let active, active.isRunning, preferences.endAlert else {
            Reminders.cancelGoal()
            return
        }
        await Reminders.scheduleGoal(at: active.goalDate, goalHours: active.goalHours)
    }
}
