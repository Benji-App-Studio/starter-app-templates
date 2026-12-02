import SwiftUI

/// The hero: a kitchen-timer dial. With `onSet` it can be turned: drag anywhere on it and the wedge
/// follows the finger, one haptic detent per minute, stopping hard at 1 and 60. Without `onSet` it
/// only shows `minutes` (a running session passes the time left, so the wedge unwinds).
struct DialView<Content: View>: View {
    /// Minutes the wedge shows, 0...60. Fractional while a session runs.
    let minutes: Double
    var tint = Theme.accent
    /// How changes to `minutes` animate; nil for a running session, which updates every second.
    var animation: Animation? = Motion.dial
    /// What VoiceOver calls a dial that cannot be turned ("Time left", "Your dial").
    var spokenLabel = ""
    /// What VoiceOver reads as its value ("12 minutes left").
    var spokenValue = ""
    /// Prints 0, 5, 10 … 55 on the rim. Only the large Focus dial has the room for it.
    var showsNumerals = false
    /// Called with whole minutes as the dial is turned. Nil makes the dial read-only.
    var onSet: ((Int) -> Void)?
    @ViewBuilder var content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var diameter: CGFloat = 0
    /// The wedge angle while a finger is on the dial; nil otherwise.
    @State private var dragDegrees: Double?
    @State private var lastAngle: Double?
    @State private var releases = 0

    private static var degreesPerMinute: Double { 360 / Double(Theme.Dial.maxMinutes) }
    private var degrees: Double { dragDegrees ?? minutes.clamped(to: 0...Double(Theme.Dial.maxMinutes)) * Self.degreesPerMinute }
    private var wedgeDiameter: CGFloat { diameter * (1 - 2 * (Theme.Dial.rimInset + Theme.Dial.tickBand)) }
    private var capDiameter: CGFloat { wedgeDiameter * Theme.Dial.cap }
    private var knobDiameter: CGFloat { max(Theme.Size.goalDotLarge, diameter * Theme.Dial.knob * 2) }
    private var isInteractive: Bool { onSet != nil }

    var body: some View {
        ZStack {
            DialTicks(numerals: showsNumerals)

            Circle()
                .fill(Theme.raised)
                .stroke(Theme.hairline, lineWidth: Theme.Dial.faceStroke)
                .frame(width: wedgeDiameter, height: wedgeDiameter)

            DialWedge(degrees: degrees)
                .fill(tint)
                .frame(width: wedgeDiameter, height: wedgeDiameter)

            Circle()
                .fill(Theme.raised)
                .stroke(Theme.hairline, lineWidth: Theme.Dial.faceStroke)
                .shadow(color: Theme.Elevation.capShadow, radius: Theme.Elevation.capRadius, y: Theme.Elevation.capY)
                .frame(width: capDiameter, height: capDiameter)

            DialKnob(tint: tint, diameter: knobDiameter, strokeWidth: max(Theme.Dial.minKnobStroke, diameter * Theme.Dial.knobStroke))
                .offset(y: -wedgeDiameter / 2)
                .rotationEffect(.degrees(degrees))
                .opacity(degrees > 0.5 || isInteractive ? 1 : 0)

            content
                .frame(width: capDiameter * Theme.Dial.capContent, height: capDiameter * Theme.Dial.capContent)
        }
        .aspectRatio(1, contentMode: .fit)
        .onGeometryChange(for: CGFloat.self) { proxy in
            min(proxy.size.width, proxy.size.height)
        } action: { newValue in
            // A new dial often appears inside an animated change; its size must not grow from zero.
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) { diameter = newValue }
        }
        .animation(dragDegrees == nil && !reduceMotion ? animation : nil, value: minutes)
        .animation(reduceMotion ? nil : Motion.dial, value: tint)
        .contentShape(.circle)
        .gesture(turn, isEnabled: isInteractive)
        .sensoryFeedback(.selection, trigger: isInteractive ? Int(minutes.rounded()) : 0)
        .sensoryFeedback(.impact(weight: .light), trigger: releases)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isInteractive ? "Session length" : spokenLabel)
        .accessibilityValue(isInteractive ? TimeFormat.spokenMinutes(Int(minutes.rounded())) : spokenValue)
        .modifier(DialAdjustable(minutes: Int(minutes.rounded()), onSet: onSet))
    }

    /// Turning adds the change in the finger's angle since the last move, so the wedge moves from
    /// wherever it was grabbed (no jump) and cannot wrap past 60 or below 1.
    private var turn: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onChanged { value in
                // Near the centre the angle swings wildly with tiny moves; ignore that spot.
                let center = CGPoint(x: diameter / 2, y: diameter / 2)
                guard hypot(value.location.x - center.x, value.location.y - center.y) > diameter * Theme.Dial.deadZone else {
                    // Re-grab on the way out, so crossing the centre never jumps the wedge.
                    lastAngle = nil
                    return
                }
                let angle = angle(of: value.location)
                let start = dragDegrees ?? degrees
                var delta = angle - (lastAngle ?? angle)
                if delta > 180 { delta -= 360 } else if delta < -180 { delta += 360 }
                lastAngle = angle
                let next = (start + delta).clamped(to: Self.degreesPerMinute...360)
                dragDegrees = next
                let minute = Int((next / Self.degreesPerMinute).rounded())
                if minute != Int(minutes.rounded()) {
                    onSet?(minute)
                }
            }
            .onEnded { _ in
                lastAngle = nil
                releases += 1
                // Settle on the exact minute: the wedge eases the last fraction of a detent.
                withAnimation(reduceMotion ? nil : Motion.dial) {
                    dragDegrees = nil
                }
            }
    }

    /// Clockwise angle of a point from 12 o'clock, 0..<360.
    private func angle(of point: CGPoint) -> Double {
        let center = diameter / 2
        let radians = atan2(point.x - center, center - point.y)
        let degrees = radians * 180 / .pi
        return degrees < 0 ? degrees + 360 : degrees
    }
}
