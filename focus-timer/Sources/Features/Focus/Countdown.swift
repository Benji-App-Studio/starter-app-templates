import SwiftUI

/// The big mm:ss left in the running phase, read from the end time every second. Past the end it
/// counts the extra time up. Each second rolls; with Reduce Motion the digits just change.
struct Countdown: View {
    let session: TimerSession
    var tint: Color = Theme.onColor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.periodic(from: session.startedAt, by: 1)) { context in
            let seconds = Int(session.left(at: context.date).rounded(.up))
            let left = session.isOvertime ? min(seconds, 0) : max(seconds, 0)
            Text((session.isOvertime ? "+" : "") + Self.format(abs(left)))
                .font(Theme.Typeface.countdown)
                .monospacedDigit()
                .foregroundStyle(tint)
                .contentTransition(.numericText(countsDown: !session.isOvertime))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityLabel("\(Self.spoken(abs(left))) \(session.isOvertime ? "extra" : "left")")
                .animation(reduceMotion ? nil : Motion.quick, value: left)
        }
    }

    /// "1 minute, 5 seconds", for VoiceOver.
    private static func spoken(_ seconds: Int) -> String {
        Duration.seconds(seconds).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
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
