import SwiftUI

/// The hero: a tumbler that fills to a level. Its surface is two slow sine layers that drift all the
/// time (the app's one ambient loop) and swell after a pour, then settle without overshoot. Under Reduce
/// Motion the surface holds still and a new level crossfades in.
struct WaterGlass: View {
    /// 0 (empty) to 1 (full); higher values draw full.
    let level: Double
    /// When the last drink landed; the wave swells from this moment.
    var lastPour: Date?
    var showsMarks = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var clamped: Double { min(1, max(0, level)) }

    var body: some View {
        ZStack {
            TimelineView(.animation(paused: reduceMotion)) { timeline in
                GlassDrawing(
                    level: clamped,
                    time: reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate,
                    swell: reduceMotion ? 0 : swell(at: timeline.date),
                    showsMarks: showsMarks
                )
            }
            // Under Reduce Motion each level is its own drawing, so a change is a crossfade.
            .id(reduceMotion ? clamped : -1)
            .transition(.opacity)
        }
        .aspectRatio(1 / Theme.GlassShape.aspect, contentMode: .fit)
        .animation(reduceMotion ? Motion.quick : Motion.pour, value: clamped)
    }

    /// The pour's swell: rises over a quarter second, then fades away exponentially. Never negative,
    /// so the wave grows and calms but does not ring.
    private func swell(at date: Date) -> Double {
        guard let lastPour else { return 0 }
        let age = date.timeIntervalSince(lastPour)
        guard age >= 0 else { return 0 }
        if age < Theme.Wave.rise {
            return sin(age / Theme.Wave.rise * .pi / 2)
        }
        let value = exp(-(age - Theme.Wave.rise) / Theme.Wave.decay)
        return value < 0.002 ? 0 : value
    }
}
