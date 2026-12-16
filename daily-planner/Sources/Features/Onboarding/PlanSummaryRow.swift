import SwiftUI

/// A line of "Your Dayline plan": the task's circle, a dashed line down to the next one, its time
/// and title, and the ring. A wake-up that has already passed shows as done.
struct PlanSummaryRow: View {
    let symbol: String
    let color: TaskColor
    let title: String
    let time: String
    var height: CGFloat = 44
    var isDone = false
    var showsConnector = true

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            VStack(spacing: 0) {
                Capsule()
                    .fill(color.color)
                    .frame(width: 44, height: max(height, 44))
                    .overlay(alignment: .top) {
                        Image(systemName: symbol)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Theme.onAccent)
                            .frame(height: 44)
                    }
                if showsConnector {
                    DashedConnector(color: color.color.opacity(0.55))
                        .frame(width: 44, height: 22)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(time)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text(title)
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(isDone ? Theme.muted : Theme.ink)
                    .strikethrough(isDone, color: Theme.muted)
            }
            .padding(.top, 2)
            Spacer(minLength: 0)
            ZStack {
                Circle().strokeBorder(color.color, lineWidth: 2)
                if isDone {
                    Circle().fill(color.color)
                    Image(systemName: "checkmark").font(.caption.weight(.bold)).foregroundStyle(Theme.onAccent)
                }
            }
            .frame(width: 24, height: 24)
            .padding(.top, 10)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(isDone ? "Done" : "")
    }
}
