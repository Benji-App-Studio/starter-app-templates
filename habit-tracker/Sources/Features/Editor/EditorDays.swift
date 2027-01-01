import SwiftUI

/// On which days, and in which part of the day.
struct EditorDays: View {
    @Binding var draft: HabitDraft
    let isNew: Bool

    private var footer: String {
        if draft.days.isEmpty { return "Pick at least one day." }
        let days = Weekdays.describe(draft.days)
        return isNew ? days : "\(days). Changes start today; days before stay as they were."
    }

    var body: some View {
        EditorSection(title: "When", footer: footer) {
            VStack(spacing: Theme.Spacing.md) {
                WeekdayPicker(days: $draft.days, ink: draft.color)
                    .padding(.horizontal, -Theme.Spacing.xs)
                FlowLayout {
                    ForEach(TimeOfDay.allCases) { time in
                        let isOn = draft.time == time
                        Button { draft.time = time } label: {
                            Text(time.title)
                                .font(Theme.Typeface.label)
                                .foregroundStyle(isOn ? Theme.paper : Theme.ink)
                                .padding(.horizontal, 13)
                                .frame(minHeight: Theme.Size.tapTarget)
                                .background(isOn ? Theme.ink : Theme.sunken, in: .capsule)
                                .contentShape(.capsule)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
            }
            .padding(.vertical, Theme.Spacing.md)
        }
        .animation(Motion.quick, value: draft.time)
        .sensoryFeedback(.selection, trigger: draft.time)
    }
}
