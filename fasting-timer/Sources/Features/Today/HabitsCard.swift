import SwiftUI

/// Healthy habits for today, checked with a tap.
struct HabitsCard: View {
    let done: Set<String>
    let onToggle: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Healthy habits")
            VStack(spacing: 0) {
                ForEach(HabitsConfig.habits) { habit in
                    Button { onToggle(habit.id) } label: {
                        HStack(spacing: Theme.Spacing.sm) {
                            Image(systemName: habit.symbol).foregroundStyle(Theme.success).frame(width: Theme.Size.icon)
                            Text(habit.text).font(Theme.Typeface.callout).foregroundStyle(Theme.ink)
                            Spacer()
                            CheckMark(isOn: done.contains(habit.id), isSquare: true)
                        }
                        .frame(minHeight: Theme.Size.optionHeight - 8)
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(done.contains(habit.id) ? .isSelected : [])
                    if habit.id != HabitsConfig.habits.last?.id { Divider() }
                }
            }
            .card(padding: Theme.Spacing.md)
        }
        .sensoryFeedback(.selection, trigger: done)
    }
}
