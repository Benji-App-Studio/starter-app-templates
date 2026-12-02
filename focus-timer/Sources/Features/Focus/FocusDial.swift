import SwiftUI

/// Picks what the dial shows for each timer state: turnable when idle, unwinding while a session
/// runs (the countdown sits on the cap), full and green when a session was saved. In every state
/// it is the large dial with its minutes printed on the rim.
struct FocusDial: View {
    let state: TimerState
    let minutes: Int
    let onSet: (Int) -> Void

    var body: some View {
        ZStack {
            switch state {
            case .idle:
                DialView(minutes: Double(minutes), showsNumerals: true, onSet: onSet) {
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
                    spokenLabel: "Paused",
                    spokenValue: TimeFormat.spokenRemaining(remaining),
                    showsNumerals: true
                ) {
                    DialReading(number: TimeFormat.clock(remaining), caption: "Paused", dimmed: true)
                }
                .transition(.opacity)
            case .done(_, let minutes, _):
                DialView(
                    minutes: Double(minutes),
                    tint: Theme.breakTone,
                    spokenLabel: "Session saved",
                    spokenValue: TimeFormat.spokenMinutes(minutes),
                    showsNumerals: true
                ) {
                    DoneReading(minutes: minutes)
                }
                .transition(.opacity)
            }
        }
    }
}
