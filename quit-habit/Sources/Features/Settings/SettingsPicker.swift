import SwiftUI

/// The habit or currency picker, built from the presets, or a typed amount; all saved to the profile.
struct SettingsPicker: View {
    @Environment(AppModel.self) private var model
    let sheet: SettingsSheet

    var body: some View {
        switch sheet {
        case .habit:
            PickerSheet(
                title: "What are you leaving behind?",
                options: HabitID.allCases.map { id in
                    PickerOption(id: id.rawValue, label: id.habit.label, hint: id.habit.freeLabel, symbol: id.habit.symbol)
                },
                selectedID: model.profile.habit.rawValue,
                onSelect: selectHabit
            )
        case .currency:
            PickerSheet(
                title: "Currency",
                options: QuitCurrency.allCases.map { currency in
                    PickerOption(id: currency.rawValue, label: currency.rawValue, hint: currency.format(1_234.5))
                },
                selectedID: model.profile.currency.rawValue,
                onSelect: selectCurrency
            )
        case .units:
            AmountSheet(amount: .units)
        case .cost:
            AmountSheet(amount: .cost)
        }
    }

    private func selectHabit(_ id: String) {
        guard let habit = HabitID(rawValue: id) else { return }
        model.updateProfile { $0.habit = habit }
    }

    private func selectCurrency(_ id: String) {
        guard let currency = QuitCurrency(rawValue: id) else { return }
        model.updateProfile { $0.currency = currency }
    }
}
