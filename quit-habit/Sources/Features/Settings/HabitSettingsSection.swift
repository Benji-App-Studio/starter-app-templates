import SwiftUI

/// The habit, its daily amount and cost, and the currency. Each opens a sheet; rate changes also
/// update the live counter.
struct HabitSettingsSection: View {
    @Environment(AppModel.self) private var model
    let onPick: (SettingsSheet) -> Void

    var body: some View {
        let profile = model.profile
        let habit = profile.habit.habit
        Section("Your habit") {
            SettingsValueRow(title: "Habit", symbol: habit.symbol, value: habit.label, action: pickHabit)
            SettingsValueRow(
                title: "On a typical day",
                subtitle: "\(habit.unitMany.prefix(1).uppercased() + habit.unitMany.dropFirst()) you used to have",
                symbol: "calendar",
                value: profile.unitsPerDay.formatted(),
                action: editUnits
            )
            SettingsValueRow(
                title: "Daily spend",
                subtitle: "What it used to cost",
                symbol: "banknote",
                value: profile.currency.format(profile.costPerDay),
                action: editCost
            )
            SettingsValueRow(title: "Currency", symbol: "dollarsign.circle", value: profile.currency.rawValue, action: pickCurrency)
        }
        .listRowBackground(Theme.surface)
    }

    private func pickHabit() {
        onPick(.habit)
    }

    private func editUnits() {
        onPick(.units)
    }

    private func editCost() {
        onPick(.cost)
    }

    private func pickCurrency() {
        onPick(.currency)
    }
}
