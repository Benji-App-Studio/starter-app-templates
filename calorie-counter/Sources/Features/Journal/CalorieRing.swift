import SwiftUI

/// The big ring: calories left in the middle, filling as the day's food adds up. Turns the warning
/// colour, with words, once past the target.
struct CalorieRing: View {
    let eaten: Int
    let target: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var left: Int { target - eaten }
    private var progress: Double { target > 0 ? min(Double(eaten) / Double(target), 1) : 0 }

    var body: some View {
        ZStack {
            Circle().stroke(Theme.track, lineWidth: 12)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(left < 0 ? Theme.over : Theme.accent, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(Motion.ring(reduceMotion: reduceMotion), value: progress)
            VStack(spacing: 0) {
                Text(abs(left), format: .number)
                    .font(Theme.Typeface.bigNumber)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text(left < 0 ? "Cal over" : "Cal left")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(left < 0 ? Theme.over : Theme.muted)
            }
        }
        .frame(width: Theme.Size.ring, height: Theme.Size.ring)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(left < 0 ? "\(-left) calories over target" : "\(left) calories left of \(target)")
    }
}
