import SwiftUI

/// A toggle with a time, bound to one reminder slot in `AppModel`.
struct ReminderSlotRow: View {
    let kind: ReminderSlot.Kind
    let label: String
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let index = model.slotIndex(kind)
        let isOn = model.reminders[index].isOn
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Toggle(isOn: $model.reminders[index].isOn) {
                Label(label.uppercased(), systemImage: kind.symbol)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.secondary)
            }
            .tint(Theme.success)
            DatePicker("Time", selection: $model.reminders[index].time, displayedComponents: .hourAndMinute)
                .font(Theme.Typeface.body.weight(.medium))
                .foregroundStyle(Theme.ink)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .disabled(!isOn)
                .opacity(isOn ? 1 : 0.5)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
        .animation(Motion.quick, value: isOn)
        .sensoryFeedback(.selection, trigger: isOn)
    }
}
