import SwiftUI

/// The arc of cents ticks from -50 to +50 with the needle, and the note heard in the middle.
/// Green inside the in-tune band, amber close, red far.
struct TunerDial: View {
    let cents: Double
    let hasSignal: Bool
    let isInTune: Bool
    /// The target note of the active string, e.g. "E".
    let noteName: String?
    let octave: Int?
    /// A smaller dial for pictures (onboarding, the paywall phone).
    var compact = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Half the sweep of the arc in degrees.
    private let sweep = 62.0
    // No "0": the resting needle stands there and would cover it.
    private let labels = [-40, -20, 20, 40]

    private var color: Color {
        guard hasSignal else { return Theme.muted }
        if isInTune || abs(cents) <= TunerEngine.tolerance { return Theme.success }
        return abs(cents) <= 15 ? Theme.warning : Theme.danger
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            GeometryReader { proxy in
                let size = proxy.size
                let radius = min(size.width / 2 / sin(sweep * .pi / 180) * 0.95, size.height * 1.2)
                let pivot = CGPoint(x: size.width / 2, y: radius + Theme.Spacing.lg)
                ZStack {
                    pointer(pivot: pivot, radius: radius)
                    ticks(pivot: pivot, radius: radius)
                    tickLabels(pivot: pivot, radius: radius - 30)
                    needle(pivot: pivot, radius: radius)
                }
            }
            .frame(height: Theme.Size.dialHeight * (compact ? 0.55 : 0.85))
            readout
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private func angle(for value: Double) -> Angle {
        .degrees(value / TunerEngine.range * sweep)
    }

    private func point(pivot: CGPoint, radius: CGFloat, angle: Angle) -> CGPoint {
        CGPoint(x: pivot.x + radius * sin(angle.radians), y: pivot.y - radius * cos(angle.radians))
    }

    private func ticks(pivot: CGPoint, radius: CGFloat) -> some View {
        Canvas { context, _ in
            for step in stride(from: -50, through: 50, by: 2) {
                let major = step % 10 == 0
                let length: CGFloat = major ? 16 : 8
                let a = angle(for: Double(step))
                var path = Path()
                path.move(to: point(pivot: pivot, radius: radius, angle: a))
                path.addLine(to: point(pivot: pivot, radius: radius - length, angle: a))
                let inBand = abs(Double(step)) <= TunerEngine.tolerance
                let tickColor = inBand ? Theme.success : (major ? Theme.ink.opacity(0.7) : Theme.muted.opacity(0.5))
                context.stroke(path, with: .color(tickColor), style: StrokeStyle(lineWidth: major ? Theme.Stroke.dial : Theme.Stroke.hairline + 1, lineCap: .round))
            }
        }
    }

    /// A small triangle above the centre tick: where the needle should rest.
    private func pointer(pivot: CGPoint, radius: CGFloat) -> some View {
        Image(systemName: "arrowtriangle.down.fill")
            .font(.system(size: compact ? 8 : 12, weight: .bold))
            .foregroundStyle(isInTune ? Theme.success : Theme.ink)
            .shadow(color: isInTune ? Theme.success.opacity(0.8) : .clear, radius: Theme.glowRadius / 2)
            .position(x: pivot.x, y: pivot.y - radius - (compact ? 8 : 12))
    }

    private func tickLabels(pivot: CGPoint, radius: CGFloat) -> some View {
        ForEach(labels, id: \.self) { value in
            Text(value > 0 ? "+\(value)" : "\(value)")
                .font(Theme.Typeface.small.monospacedDigit())
                .foregroundStyle(Theme.muted)
                .position(point(pivot: pivot, radius: radius, angle: angle(for: Double(value))))
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// The needle is laid out at the pivot, pushed up to the arc, then turned about the pivot: the
    /// offset does not move the layout frame, so the rotation's centre stays on the pivot.
    private func needle(pivot: CGPoint, radius: CGFloat) -> some View {
        Capsule()
            .fill(color)
            .frame(width: Theme.Stroke.needle, height: 56)
            .shadow(color: color.opacity(0.9), radius: Theme.glowRadius / 2)
            .offset(y: -(radius - 20))
            .rotationEffect(angle(for: hasSignal ? cents : 0))
            .position(pivot)
            .opacity(hasSignal ? 1 : 0.45)
            .animation(Motion.animation(Motion.needle, reduceMotion: reduceMotion), value: cents)
            .animation(Motion.animation(Motion.feedback, reduceMotion: reduceMotion), value: hasSignal)
    }

    private var readout: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(noteName ?? "–")
                    .font(compact ? Theme.Typeface.answer : Theme.Typeface.note)
                    .foregroundStyle(hasSignal ? color : (noteName == nil ? Theme.track : Theme.ink))
                    .contentTransition(.opacity)
                if let octave {
                    Text("\(octave)")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.muted)
                }
            }
            .shadow(color: isInTune ? Theme.success.opacity(0.6) : .clear, radius: Theme.glowRadius)
            Text(statusText)
                .font(compact ? Theme.Typeface.caption.weight(.semibold) : Theme.Typeface.headline)
                .foregroundStyle(hasSignal ? color : Theme.muted)
                .contentTransition(.opacity)
                .accessibilityIdentifier("tuner-status")
        }
        .animation(Motion.animation(Motion.feedback, reduceMotion: reduceMotion), value: statusText)
    }

    private var statusText: String {
        guard hasSignal else { return "Pluck a string" }
        if isInTune { return "In tune" }
        let rounded = Int(cents.rounded())
        if abs(cents) <= TunerEngine.tolerance { return "Hold it…" }
        return rounded < 0 ? "Tune up · \(rounded) cents" : "Tune down · +\(rounded) cents"
    }

    private var accessibilityText: String {
        guard hasSignal, let noteName else { return "Tuner. Pluck a string." }
        return "\(noteName). \(statusText)"
    }
}
