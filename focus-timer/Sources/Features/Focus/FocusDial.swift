import SwiftUI

/// Picks what the dial shows for each timer state: turnable when idle, unwinding while a session
/// runs (the countdown sits on the cap), full and green when a session was saved.
struct FocusDial: View {
    let state: TimerState
    let minutes: Int
    let onSet: (Int) -> Void

    var body: some View {
        ZStack {
            switch state {
            case .idle:
                DialView(minutes: Double(minutes), onSet: onSet) {
                    DialReading(number: "\(minutes)", caption: "minutes", numericValue: Double(minutes))
                }
                .transition(.opacity)
            case .running(let active, let endsAt, _):
                RunningDial(active: active, endsAt: endsAt)
                    .transition(.opacity)
            case .paused(let active, let remaining):
                DialView(
                    minutes: remaining / 60,
                    tint: active.phase == .focus ? Theme.accent : Theme.breakTone,
                    animation: nil,
                    accessibilityText: "Paused, \(TimeFormat.spokenRemaining(remaining))"
                ) {
                    DialReading(number: TimeFormat.clock(remaining), caption: "Paused", dimmed: true)
                }
                .transition(.opacity)
            case .done(_, let minutes, _):
                DialView(minutes: Double(minutes), tint: Theme.breakTone, accessibilityText: "\(minutes) minutes saved") {
                    DoneReading(minutes: minutes)
                }
                .transition(.opacity)
            }
        }
    }
}
