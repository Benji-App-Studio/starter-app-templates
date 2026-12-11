import SwiftUI

/// The countdown: a ring that fills through the phase and the seconds left in the middle.
struct TimerRing: View {
    let seconds: Int
    let progress: Double
    let tint: Color
    let isPaused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var secondsLabel: String {
        seconds == 1 ? "1 second left" : "\(seconds) seconds left"
    }

    var body: some View {
        ZStack {
            Circle().fill(Theme.surface)
            Circle().stroke(Theme.well, lineWidth: 8)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(tint, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(Motion.animation(Motion.tick, reduceMotion: reduceMotion), value: progress)
            Text("\(seconds)")
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(countsDown: true))
                .animation(Motion.tick, value: seconds)
        }
        .frame(width: 104, height: 104)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isPaused ? "Paused, \(secondsLabel)" : secondsLabel)
        .accessibilityAddTraits(.updatesFrequently)
        // A light tap on each of the last three seconds, so the change is felt without looking.
        .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: seconds) { _, new in
            !isPaused && (1...3).contains(new)
        }
    }
}
