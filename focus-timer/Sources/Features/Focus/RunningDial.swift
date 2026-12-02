import SwiftUI

/// The dial during a session. It redraws once a second, on the same fraction of a second as the
/// end time, so the clock turns over exactly when a second passes. A minute of wedge is six
/// degrees, so a second is a tenth of one: the steps are too small to see and it reads as unwinding.
struct RunningDial: View {
    let active: ActivePhase
    let endsAt: Date

    /// A moment in the past that lands on the same fraction of a second as `endsAt`.
    private var anchor: Date {
        endsAt.addingTimeInterval(-TimeInterval(active.minutes * 60 + 60).rounded(.up))
    }

    var body: some View {
        TimelineView(.periodic(from: anchor, by: 1)) { context in
            let left = max(0, endsAt.timeIntervalSince(context.date))
            DialView(
                minutes: left / 60,
                tint: active.phase == .focus ? Theme.accent : Theme.breakTone,
                animation: nil,
                accessibilityText: TimeFormat.spokenRemaining(left)
            ) {
                DialReading(number: TimeFormat.clock(left), caption: "of \(active.minutes) min")
            }
        }
    }
}
