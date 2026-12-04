import SwiftUI

/// "This is your plan for today": three tasks, each checked from saved data and tappable.
struct DailyPlanCard: View {
    let tasks: [DailyTask]

    private var done: Int { tasks.filter(\.isDone).count }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                SectionHeader(title: "This is your plan for today")
                Text("\(done)/\(tasks.count)")
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(done == tasks.count ? Theme.success : Theme.muted)
                    .contentTransition(.numericText())
            }
            ForEach(tasks) { task in
                Button(action: task.action) {
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: task.symbol)
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                            .background(Theme.accentSoft, in: .circle)
                        Text(task.title)
                            .font(Theme.Typeface.callout.weight(.medium))
                            .foregroundStyle(Theme.ink)
                            .strikethrough(task.isDone, color: Theme.muted)
                        Spacer()
                        CheckMark(isOn: task.isDone)
                    }
                    .padding(Theme.Spacing.sm)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                }
                .buttonStyle(PressStyle())
                .accessibilityElement(children: .combine)
                .accessibilityValue(task.isDone ? "Done" : "Not done")
            }
        }
        .sensoryFeedback(.success, trigger: done) { old, new in new > old }
        .animation(Motion.quick, value: done)
    }
}
