import SwiftUI

/// Choose when Noa reminds you: morning, midday, evening or never. The exact time can be set under it.
struct ReminderPicker: View {
    @Binding var isOn: Bool
    @Binding var time: Date
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: typeSize.isAccessibilitySize ? 1 : 2)
        VStack(spacing: Theme.Spacing.sm) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                ForEach(ReminderMoment.allCases, id: \.self) { moment in
                    OptionBox(title: moment.title, isSelected: isOn && ReminderMoment(at: time) == moment, fillsWidth: true) {
                        time = ReminderClock.date(from: moment.minutes)
                        isOn = true
                    }
                }
                OptionBox(title: "No reminder", isSelected: !isOn, fillsWidth: true) { isOn = false }
            }
            // The row keeps its place, so nothing moves when you turn the reminder on.
            DatePicker("Remind me at", selection: $time, displayedComponents: .hourAndMinute)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .frame(minHeight: Theme.Size.tapTarget)
                .disabled(!isOn)
                .opacity(isOn ? 1 : 0.35)
                .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: isOn)
        }
        .sensoryFeedback(.selection, trigger: isOn)
        .sensoryFeedback(.selection, trigger: ReminderMoment(at: time))
    }
}
