import SwiftData
import SwiftUI

/// The subscribed app: Today, History, Settings, with the cup shelf in the tab bar's accessory so a
/// drink is one tap away from any tab.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(DrinkLog.self) private var log
    @Environment(\.modelContext) private var context
    @State private var tab = MainTab.today
    @State private var isPouringCustom = false

    private var goalMl: Int { settings.goalMl(answers: model.answers) }

    var body: some View {
        @Bindable var log = log
        TabView(selection: $tab) {
            Tab("Today", systemImage: "drop", value: .today) {
                TodayView(onShowReminders: showSettings)
            }
            Tab("History", systemImage: "chart.bar", value: .history) {
                HistoryView(onShowToday: showToday)
            }
            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
        .tabViewBottomAccessory {
            CupShelf(
                unit: settings.unit,
                change: log.lastChange,
                onPour: pour,
                onCustom: showCustom,
                onUndo: undo,
                onDismiss: log.dismiss
            )
            .fontDesign(.rounded)
            // The accessory has a fixed height; past this size the cups show the large content
            // viewer on a long press instead of growing.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .sheet(isPresented: $isPouringCustom) {
            AmountSheet(
                title: "Custom amount",
                unit: settings.unit,
                initialMl: Volume.glassMl,
                limits: .drink,
                submitTitle: { ml in ml > 0 ? "Add \(Volume.amount(ml, in: settings.unit))" : "Add" },
                onSubmit: pour
            )
        }
        .noticeAlert($log.failure)
        // A soft tap as the drink lands, wherever it was poured from.
        .sensoryFeedback(.impact(flexibility: .soft), trigger: log.lastPour)
    }

    private func pour(_ amountMl: Int) {
        log.pour(amountMl, goalMl: goalMl, context: context)
    }

    private func undo() {
        log.undo(context: context)
    }

    private func showCustom() {
        isPouringCustom = true
    }

    private func showSettings() {
        tab = .settings
    }

    private func showToday() {
        tab = .today
    }
}
