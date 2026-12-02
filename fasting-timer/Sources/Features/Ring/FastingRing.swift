import SwiftUI

/// The hero: a ring with hour ticks around it and an arc that fills clockwise. On the timer the
/// arc is the fast so far and the marker at twelve o'clock is the goal; when the goal is reached
/// the arc and the marker turn gold. In onboarding the same ring is a 24-hour dial whose arc is
/// the fasting window. The centre content is laid out inside the hole.
struct FastingRing<Center: View>: View {
    /// One tick per hour of the goal (24 for a whole day).
    var tickCount: Int
    /// Where the arc starts, as a share of the circle clockwise from twelve o'clock.
    var arcStart: Double = 0
    /// 0...1 of the circle.
    var arcLength: Double
    var reached = false
    /// Where the goal marker sits; nil hides it.
    var markerPosition: Double? = 0
    var stroke: CGFloat = Theme.Ring.stroke
    @ViewBuilder var center: Center

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var arcColor: Color { reached ? Theme.gold : Theme.accent }

    var body: some View {
        RingLabelLayout(stroke: stroke) {
            ZStack {
                ticks(lit: false, major: false, color: Theme.track, width: Theme.Ring.tickWidth)
                ticks(lit: false, major: true, color: Theme.track, width: Theme.Ring.majorTickWidth)
                ticks(lit: true, major: false, color: arcColor, width: Theme.Ring.tickWidth)
                ticks(lit: true, major: true, color: arcColor, width: Theme.Ring.majorTickWidth)
                RingTrack(stroke: stroke)
                    .stroke(Theme.track, lineWidth: stroke)
                RingArc(start: arcStart, length: arcLength, stroke: stroke)
                    .stroke(arcColor, style: StrokeStyle(lineWidth: stroke, lineCap: .round))
                if let markerPosition {
                    RingMarker(position: markerPosition, stroke: stroke)
                        .fill(reached ? Theme.gold : Theme.background)
                        .stroke(reached ? Theme.gold : Theme.accent, lineWidth: Theme.Ring.markerBorder)
                }
            }
            .animation(reduceMotion ? nil : Motion.ring, value: arcStart)
            .animation(reduceMotion ? nil : Motion.ring, value: arcLength)
            .animation(Motion.ring, value: reached)
            .accessibilityHidden(true)

            center
                .multilineTextAlignment(.center)
        }
    }

    private func ticks(lit: Bool, major: Bool, color: Color, width: CGFloat) -> some View {
        HourTicks(start: arcStart, length: arcLength, count: tickCount, stroke: stroke, lit: lit, major: major)
            .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round))
    }
}
