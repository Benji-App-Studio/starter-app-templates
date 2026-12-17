import SwiftUI

/// The squeeze-and-relax guide: a glowing ember that closes in while you squeeze and opens as you
/// let go, inside a ring of ticks that lights once round per phase, with the seconds left in the middle.
struct PulseView: View {
    let phase: Phase
    let remaining: Int
    /// 0–1 through the phase at a moment; the ring reads it every frame.
    let progress: (Date) -> Double
    let isPaused: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var tint: Color {
        switch phase.kind {
        case .squeeze, .work: Theme.accent
        case .exhale: Theme.steel
        case .relax, .inhale: Theme.positive
        case .ready, .rest: Theme.muted
        }
    }

    private var scale: CGFloat {
        guard !reduceMotion else { return 1 }
        return phase.kind.isEffort ? Motion.pulseSqueezed : Motion.pulseRest
    }

    var body: some View {
        ZStack {
            TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 20, paused: isPaused)) { context in
                TickRing(progress: progress(context.date), tint: tint)
            }
            Circle()
                .fill(RadialGradient(colors: [tint.opacity(0.95), tint.opacity(0.35)],
                                     center: .center, startRadius: 0, endRadius: Theme.Size.pulse / 2))
                .padding(Theme.Spacing.xl)
                .scaleEffect(scale)
                .animation(Motion.animation(Motion.pulse(seconds: phase.seconds), reduceMotion: reduceMotion), value: phase.id)
                .shadow(color: tint.opacity(0.45), radius: phase.kind.isEffort ? Theme.Spacing.lg : Theme.Spacing.xs)
            VStack(spacing: Theme.Spacing.xxs) {
                Text(isPaused ? "Paused" : phase.kind.title)
                    .font(Theme.Typeface.title3)
                Text("\(remaining)")
                    .font(Theme.Typeface.timer.monospacedDigit())
                    .contentTransition(.numericText(countsDown: true))
                    .motion(Motion.tick, value: remaining)
            }
            .foregroundStyle(Theme.onStage)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .frame(width: Theme.Size.pulse, height: Theme.Size.pulse)
        .animation(Motion.quick, value: tint)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isPaused ? "Paused" : phase.kind.title)
        .accessibilityValue("\(remaining) seconds left")
    }
}
