import SwiftUI

/// The hold countdown: a ring that fills through the segment and the seconds left in the middle.
struct HoldRing: View {
    let seconds: Int
    let progress: Double
    let isPaused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var secondsLabel: String {
        seconds == 1 ? "1 second left" : "\(seconds) seconds left"
    }

    var body: some View {
        ZStack {
            Circle().stroke(Theme.Player.control, lineWidth: Theme.Size.ringStroke)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Theme.Player.accent, style: StrokeStyle(lineWidth: Theme.Size.ringStroke, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(Motion.animation(Motion.tick, reduceMotion: reduceMotion), value: progress)
            Text("\(seconds)")
                .font(Theme.Typeface.timer)
                .monospacedDigit()
                .foregroundStyle(Theme.Player.ink)
                .contentTransition(.numericText(countsDown: true))
                .animation(Motion.tick, value: seconds)
        }
        .frame(width: Theme.Size.ring, height: Theme.Size.ring)
        .opacity(isPaused ? 0.6 : 1)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isPaused ? "Paused, \(secondsLabel)" : secondsLabel)
        .accessibilityAddTraits(.updatesFrequently)
    }
}
