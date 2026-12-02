import SwiftUI

/// The block under the dial. It keeps one height in every state (set by `FocusView`) so the dial
/// never jumps; in a session it shrinks to one line and Pause, and the rest recedes.
struct FocusControls: View {
    let state: TimerState
    let minutes: Int
    @Binding var label: String
    let suggestions: [String]
    let onStart: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            switch state {
            case .idle:
                IdleControls(minutes: minutes, label: $label, suggestions: suggestions, onStart: onStart)
                    .transition(.opacity)
            case .running(let active, let endsAt, _):
                SessionControls(active: active, note: "Ends at \(TimeFormat.time(endsAt)). Put the phone down.", isPaused: false)
                    .transition(.opacity)
            case .paused(let active, let remaining):
                SessionControls(active: active, note: "Paused with \(TimeFormat.clock(remaining)) left", isPaused: true)
                    .transition(.opacity)
            case .done(let label, let minutes, let breakMinutes):
                DoneControls(label: label, minutes: minutes, breakMinutes: breakMinutes)
                    .transition(.opacity)
            }
        }
    }
}
