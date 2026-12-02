import SwiftUI

/// The ring around a habit's symbol. It fills with a hold; when the habit is done it is full and sits
/// on the accent, so an undo hold drains it.
struct HoldRing<Center: View>: View {
    let fill: Double
    let isDone: Bool
    var size: CGFloat = Theme.Size.holdRing
    @ViewBuilder let center: Center

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let stroke = Theme.Size.ringStroke
        ZStack {
            Circle()
                .inset(by: stroke / 2)
                .fill(isDone ? Theme.onAccentSocket : Theme.sunken)
            Circle()
                .inset(by: stroke / 2)
                .stroke(isDone ? Theme.onAccentTrack : Theme.track, lineWidth: stroke)
            Circle()
                .inset(by: stroke / 2)
                .trim(from: 0, to: fill)
                .stroke(isDone ? Theme.onAccent : Theme.accent, style: StrokeStyle(lineWidth: stroke, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .opacity(fill < 0.01 ? 0 : 1)
                // Under Reduce Motion the ring never sweeps; it simply shows its new state.
                .transaction { transaction in
                    if reduceMotion { transaction.animation = nil }
                }
            // The glyph grows with text a little, but never past its socket.
            center
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .frame(width: size, height: size)
    }
}
