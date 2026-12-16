import SwiftUI

/// The Journal ring: calories left stacked in the middle, filling white over a pale track as the
/// day's food adds up. Turns the warning colour, with words, once past the target.
struct CalorieRing: View {
    let eaten: Int
    let target: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .title) private var size: CGFloat = 108

    private var left: Int { target - eaten }
    private var progress: Double { target > 0 ? min(Double(eaten) / Double(target), 1) : 0 }

    var body: some View {
        ZStack {
            Circle().stroke(Theme.surface.opacity(0.45), lineWidth: 8)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(left < 0 ? Theme.over : Theme.accent, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(Motion.ring(reduceMotion: reduceMotion), value: progress)
            VStack(spacing: 0) {
                Text(abs(left), format: .number)
                    .font(Theme.Typeface.number)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(left < 0 ? "Cal\nover" : "Cal\nleft")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(left < 0 ? Theme.over : Theme.body)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }
            .padding(Theme.Spacing.sm)
        }
        .frame(width: min(size, 180), height: min(size, 180))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(left < 0 ? "\(-left) calories over target" : "\(left) calories left of \(target)")
    }
}
