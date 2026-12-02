import SwiftData
import SwiftUI

/// The habit, its daily amount and cost, and the currency. Rate changes also update the live counter.
struct HabitSettingsSection: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    let onPick: (SettingsSheet) -> Void
    @State private var steps = 0

    var body: some View {
        let profile = model.profile
        let habit = profile.habit.habit
        Section("Your habit") {
            Button(action: pickHabit) {
                LabeledContent {
                    Text(habit.label)
                } label: {
                    Label("Habit", systemImage: habit.symbol)
                }
            }
            SettingsStepperRow(
                title: "On a typical day",
                subtitle: "\(habit.unitMany.prefix(1).uppercased() + habit.unitMany.dropFirst()) you used to have",
                symbol: "calendar",
                value: profile.unitsPerDay.formatted(),
                tick: Double(profile.unitsPerDay),
                canIncrement: profile.unitsPerDay < QuitProfile.unitsRange.upperBound,
                canDecrement: profile.unitsPerDay > QuitProfile.unitsRange.lowerBound,
                onStep: changeUnits
            )
            SettingsStepperRow(
                title: "Daily spend",
                subtitle: "What it used to cost",
                symbol: "banknote",
                value: profile.currency.format(profile.costPerDay),
                tick: profile.costPerDay,
                canIncrement: profile.costPerDay < QuitProfile.costRange.upperBound,
                canDecrement: profile.costPerDay > QuitProfile.costRange.lowerBound,
                onStep: changeCost
            )
            Button(action: pickCurrency) {
                LabeledContent {
                    Text(profile.currency.rawValue)
                } label: {
                    Label("Currency", systemImage: "dollarsign.circle")
                }
            }
        }
        .listRowBackground(Theme.surface)
        .animation(Motion.quick, value: profile)
        .sensoryFeedback(.selection, trigger: steps)
    }

    private func pickHabit() {
        onPick(.habit)
    }

    private func pickCurrency() {
        onPick(.currency)
    }

    private func changeUnits(_ direction: Int) {
        model.updateProfile { $0.stepUnits(by: direction) }
        CounterStore.updateCurrentRates(model.profile, in: context)
        steps += 1
    }

    private func changeCost(_ direction: Int) {
        model.updateProfile { $0.stepCost(by: Double(direction)) }
        CounterStore.updateCurrentRates(model.profile, in: context)
        steps += 1
    }
}
