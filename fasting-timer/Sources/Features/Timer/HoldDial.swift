import SwiftUI

/// The small ring inside the hold button. It sweeps clockwise from twelve o'clock as the finger
/// stays down; with Reduce Motion it fades in instead of sweeping.
struct HoldDial: View {
    let fill: Double
    let crossfades: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.track, lineWidth: Theme.Ring.holdStroke)
            Circle()
                .trim(from: 0, to: crossfades ? 1 : fill)
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Ring.holdStroke, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .opacity(crossfades ? fill : 1)
            Image(systemName: "moon.fill")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.accent)
        }
        .frame(width: Theme.Size.holdDial, height: Theme.Size.holdDial)
        .accessibilityHidden(true)
    }
}
