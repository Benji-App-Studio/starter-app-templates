import SwiftUI

/// The breathing orb. It grows on the in-breath and shrinks on the out-breath, read frame by frame
/// from the session clock. Under Reduce Motion it keeps one size and only its glow brightens and
/// dims, while the label and countdown carry the phase.
struct BreathOrb: View {
    let frame: BreathFrame?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let minScale = 0.5

    var body: some View {
        let level = frame?.level ?? 0
        let scale = reduceMotion ? 0.78 : minScale + (1 - minScale) * level
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                Circle()
                    .fill(.white.opacity(0.06))
                Circle()
                    .strokeBorder(.white.opacity(0.14), lineWidth: 1)
                Circle()
                    .fill(.white.opacity(0.1))
                    .scaleEffect(scale)
                Circle()
                    .fill(RadialGradient(colors: [Theme.Dusk.peach, Theme.Dusk.coral, Color(rgb: 0xB8457E)],
                                         center: .center, startRadius: 0, endRadius: side * 0.32))
                    .scaleEffect(scale * 0.72)
                    .opacity(reduceMotion ? 0.45 + 0.55 * level : 0.92)
                    .shadow(color: Theme.Dusk.coral.opacity(0.55 * (0.4 + level)), radius: 40)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(frame?.phase.title ?? " ")
                        .font(Theme.Typeface.title)
                    if let frame, !frame.finished {
                        Text("\(frame.phaseRemaining)")
                            .font(Theme.Typeface.headline.monospacedDigit())
                            .opacity(0.8)
                            .contentTransition(.numericText(countsDown: true))
                    }
                }
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.25), radius: 6)
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement()
        .accessibilityLabel(frame.map { "\($0.phase.title), \($0.phaseRemaining) seconds" } ?? "Ready")
    }
}
