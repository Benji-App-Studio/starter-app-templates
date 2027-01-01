import SwiftUI

/// The three mealtimes, each with its time and a switch. Used in the first run and in Settings.
struct MealtimeRows: View {
    @Binding var reminders: MealReminders
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        VStack(spacing: 0) {
            ForEach(MealReminders.meals) { meal in
                if meal != MealReminders.meals.first { RowLine() }
                row(meal)
            }
        }
        .card(padding: 0)
    }

    private func row(_ meal: Meal) -> some View {
        let layout = textSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        return layout {
            Toggle(isOn: $reminders[meal].isOn) { Text(meal.label) }
                .toggleStyle(CheckToggleStyle())
            DatePicker("\(meal.label) time", selection: $reminders[meal].date, displayedComponents: .hourAndMinute)
                .labelsHidden()
                .disabled(!reminders[meal].isOn)
                .opacity(reminders[meal].isOn ? 1 : 0.45)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: 60)
    }
}

/// A round tick in front of the words; the whole row can be tapped.
private struct CheckToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: configuration.isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(.title2, design: .rounded))
                    .foregroundStyle(configuration.isOn ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                configuration.label
                    .font(Theme.Typeface.strong)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 0)
            }
            .frame(minHeight: Theme.Size.target)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: configuration.isOn)
        .accessibilityAddTraits(.isToggle)
        .accessibilityValue(configuration.isOn ? "On" : "Off")
    }
}

extension MealReminders.Slot {
    /// The time as a date for the picker; only hour and minute count.
    var date: Date {
        get { Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date(timeIntervalSinceReferenceDate: 0)) ?? .now }
        set {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        }
    }
}
