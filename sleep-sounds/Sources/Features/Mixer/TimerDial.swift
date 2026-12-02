import SwiftUI

/// The fade-out timer dial: drag anywhere on it to set the minutes; every five minutes clicks.
/// When the timer is off the dial dims and keeps the last value under the finger.
struct TimerDial: View {
    @Binding var minutes: Int?
    @ScaledMetric(relativeTo: .largeTitle) private var numeralSize = Theme.Size.dialNumeral

    private let size = Theme.Size.timerDial
    private var value: Int { minutes ?? AppModel.defaultTimerMinutes }
    private var radius: CGFloat { (size - Theme.Size.dialKnob) / 2 }

    var body: some View {
        ZStack {
            ring(to: DialGeometry.sweep / 360, color: Theme.surfaceRaised)
            ring(to: DialGeometry.sweep / 360 * DialGeometry.fraction(for: value), color: Theme.accent)
            DialTicks(major: true, inset: Theme.Size.dialKnob + Theme.Spacing.xxs, length: Theme.Size.tickLengthMajor)
                .stroke(Theme.muted, style: StrokeStyle(lineWidth: Theme.Size.tickMajor, lineCap: .round))
            DialTicks(major: false, inset: Theme.Size.dialKnob + Theme.Spacing.xxs, length: Theme.Size.tickLengthMinor)
                .stroke(Theme.hairline, style: StrokeStyle(lineWidth: Theme.Size.tickMinor, lineCap: .round))

            VStack(spacing: Theme.Spacing.xs) {
                Text(minutes.map(String.init) ?? "Off")
                    .font(Theme.Typeface.numeral(numeralSize))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(value)))
                    .numeralStyle()
                Text(minutes == nil ? "plays all night" : "minutes")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, Theme.Spacing.hero)

            Circle()
                .fill(Theme.ink)
                .stroke(Theme.surface, lineWidth: Theme.Size.dialKnobRing)
                .frame(width: Theme.Size.dialKnob, height: Theme.Size.dialKnob)
                .offset(knobOffset)
        }
        .frame(width: size, height: size)
        .opacity(minutes == nil ? Theme.disabledOpacity : 1)
        .contentShape(.circle)
        .gesture(
            DragGesture(minimumDistance: 0).onChanged { drag in
                let next = DialGeometry.minutes(at: drag.location, size: size)
                if next != minutes { minutes = next }
            }
        )
        .animation(Motion.quick, value: value)
        .animation(Motion.quick, value: minutes == nil)
        .sensoryFeedback(.selection, trigger: minutes)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sleep timer")
        .accessibilityValue(minutes.map { "\($0) minutes" } ?? "Off")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: minutes = min(DialGeometry.range.upperBound, value + DialGeometry.step)
            case .decrement: minutes = max(DialGeometry.range.lowerBound, value - DialGeometry.step)
            @unknown default: break
            }
        }
    }

    private var knobOffset: CGSize {
        let radians = DialGeometry.angle(for: value) * .pi / 180
        return CGSize(width: cos(radians) * radius, height: sin(radians) * radius)
    }

    private func ring(to end: Double, color: Color) -> some View {
        Circle()
            .trim(from: 0, to: end)
            .stroke(color, style: StrokeStyle(lineWidth: Theme.Size.dialStroke, lineCap: .round))
            .rotationEffect(.degrees(DialGeometry.startAngle))
            .padding(Theme.Size.dialKnob / 2)
    }
}
