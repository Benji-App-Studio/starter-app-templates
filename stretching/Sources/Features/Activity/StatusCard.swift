import SwiftUI

/// Your status level, points, and how far to the next level.
struct StatusCard: View {
    let points: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var level: StatusLevel { StatusLevel.level(for: points) }

    private var progress: Double {
        guard let next = level.next else { return 1 }
        return Double(points - level.threshold) / Double(next.threshold - level.threshold)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Status")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onAccent.opacity(0.85))
                    Text(level.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.onAccent)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(points)")
                        .font(Theme.Typeface.stat)
                        .monospacedDigit()
                        .foregroundStyle(Theme.onAccent)
                        .contentTransition(.numericText(value: Double(points)))
                    Text(points == 1 ? "point" : "points")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.onAccent.opacity(0.85))
                }
            }
            ProgressBar(value: progress, tint: Theme.onAccent)
                .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: progress)
            Text(level.next.map { "\($0.threshold - points == 1 ? "1 point" : "\($0.threshold - points) points") to \($0.title). One point per minute stretched." }
                 ?? "The top status. Keep stretching.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.onAccent.opacity(0.9))
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
