import SwiftUI

/// One frame of the glass, drawn with `Canvas`. Only `level` animates (the water rising over 0.8 s);
/// the wave's phase and swell come from the timeline that redraws it.
@Animatable
struct GlassDrawing: View {
    var level: Double
    /// Seconds on a running clock; sets where each wave layer is in its lap.
    @AnimatableIgnored var time: TimeInterval
    /// 0 when calm, up to 1 at the peak of a pour.
    @AnimatableIgnored var swell: Double
    @AnimatableIgnored var showsMarks: Bool

    var body: some View {
        Canvas { context, size in
            let glass = GlassGeometry(size: size)
            let outline = glass.outline
            let amplitude = size.width * (Theme.Wave.ambient + Theme.Wave.kick * swell)
            let surface = glass.surfaceY(level: level)
            let frontPhase = time / Theme.Wave.frontPeriod * 2 * .pi
            let backPhase = -time / Theme.Wave.backPeriod * 2 * .pi + Theme.Wave.backOffset

            context.fill(glass.sill, with: .color(Theme.Glass.sill))
            context.fill(outline, with: .color(Theme.Glass.inside))

            if level > 0 {
                context.drawLayer { water in
                    water.clip(to: outline)
                    let back = glass.water(
                        surfaceY: surface - size.width * Theme.Wave.backLift,
                        amplitude: amplitude * Theme.Wave.backScale,
                        phase: backPhase
                    )
                    water.fill(back, with: .color(Theme.water.opacity(Theme.Glass.backWaveOpacity)))
                    water.fill(glass.water(surfaceY: surface, amplitude: amplitude, phase: frontPhase), with: .color(Theme.accent))
                }
            }

            if showsMarks {
                for mark in glass.marks {
                    context.stroke(mark, with: .color(Theme.Glass.edge), style: StrokeStyle(lineWidth: glass.markWidth, lineCap: .round))
                }
            }
            context.stroke(
                glass.highlight,
                with: .color(Theme.Glass.highlight),
                style: StrokeStyle(lineWidth: glass.highlightWidth, lineCap: .round)
            )
            context.stroke(outline, with: .color(Theme.Glass.edge), style: StrokeStyle(lineWidth: glass.edgeWidth, lineJoin: .round))
        }
    }
}
