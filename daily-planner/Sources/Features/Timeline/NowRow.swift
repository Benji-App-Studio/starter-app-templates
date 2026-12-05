import SwiftUI

/// "Now", placed in the free time it falls in: the current time and how long until the next task.
struct NowRow: View {
    let minute: Int
    let nextStart: Int?
    let onAdd: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            TimeColumn(minute: minute, emphasized: true)
            ZStack {
                DashedConnector()
                Circle()
                    .fill(.tint)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().strokeBorder(Theme.background, lineWidth: 2))
            }
            .frame(height: 64)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(message)
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(.tint)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(Motion.quick, value: minute)
                if (nextStart ?? 1440) - minute >= 30 {
                    AddTaskPill(action: onAdd)
                }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    private var message: String {
        guard let nextStart else { return "That's the plan. The rest is yours." }
        let left = nextStart - minute
        switch left {
        case ...5: return "Task nears. \(DurationText.gap(left)) to strategize."
        case ...30: return "Next up in \(DurationText.gap(left)). Ready?"
        default: return "You've got \(DurationText.gap(left)) 'til kickoff."
        }
    }
}
