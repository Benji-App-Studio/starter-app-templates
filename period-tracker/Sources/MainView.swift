import SwiftData
import SwiftUI

/// The app: Today, Calendar, the centre +, Self Care and Mine, as in the reference. Choosing + opens
/// the day editor for today and keeps the tab you were on. Settings, the paywall and the day editor
/// come up as sheets. Reminders are rebuilt whenever period days or reminder settings change.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Query(filter: #Predicate<DayLog> { $0.isPeriod }) private var periodLogs: [DayLog]
    @State private var lastTab: AppTab = .today

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Today", systemImage: "camera.macro", value: AppTab.today) { TodayView() }
            Tab("Calendar", systemImage: "calendar", value: AppTab.calendar) { CalendarView() }
            Tab("Log", systemImage: "plus.circle.fill", value: AppTab.log) { Color.clear }
            Tab("Self Care", systemImage: "leaf", value: AppTab.selfCare) { SelfCareView() }
            Tab("Mine", systemImage: "person.crop.circle", value: AppTab.mine) { MineView() }
        }
        .onChange(of: model.tab) { old, new in
            guard new == .log else {
                lastTab = new
                return
            }
            model.tab = old == .log ? lastTab : old
            model.openLog()
        }
        .sensoryFeedback(.selection, trigger: lastTab)
        .sheet(item: $model.logTarget) { target in
            LogSheet(day: target.day)
        }
        .sheet(isPresented: $model.showsSettings) {
            SettingsView()
        }
        .sheet(item: $model.presentedPaywall) { entry in
            PaywallView(entry: entry) { model.presentedPaywall = nil }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.presentedPaywall = nil }
        }
        .task(id: reminderInputs) {
            await Reminders.reschedule(math: math, settings: reminderInputs.settings)
        }
    }

    private var math: CycleMath {
        CycleMath(periodDays: periodLogs.map(\.day), defaultPeriod: model.periodLength, defaultCycle: model.cycleLength)
    }

    private var reminderInputs: ReminderInputs {
        ReminderInputs(
            days: periodLogs.map(\.day).sorted(),
            periodLength: model.periodLength,
            cycleLength: model.cycleLength,
            settings: Reminders.Settings(
                period: model.periodReminder,
                leadDays: model.periodLeadDays,
                fertile: model.fertileReminder,
                daily: model.dailyLogReminder,
                dailyHour: model.reminderHour,
                showsFertility: model.showsFertilityLine
            )
        )
    }
}
