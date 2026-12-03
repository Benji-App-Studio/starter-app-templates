import SwiftUI

/// The big mm:ss left in the running phase, read from the end time every second. Each second
/// rolls down; with Reduce Motion the digits just change.
struct Countdown: View {
    let endsAt: Date
    var tint: Color = Theme.onColor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let left = max(0, Int(endsAt.timeIntervalSince(context.date).rounded(.up)))
            Text(Self.format(left))
                .font(Theme.Typeface.countdown)
                .monospacedDigit()
                .foregroundStyle(tint)
                .contentTransition(.numericText(countsDown: true))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityLabel("\(left / 60) minutes \(left % 60) seconds left")
                .animation(reduceMotion ? nil : Motion.quick, value: left)
        }
    }

    static func format(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, secs)
            : String(format: "%02d:%02d", minutes, secs)
    }
}
