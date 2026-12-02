import SwiftUI

/// A night as a band of coloured light across the clock: the mix's hues from left to right, the
/// fade-out tapering the end to nothing, and, while it plays, a dot at how far it has got with the
/// part already played dimmed. With no timer the band runs to the edge at full strength. The
/// start and the moment of silence are printed under it. Hidden from VoiceOver: the control it
/// sits in speaks `NightSpan.spoken`.
struct NightBand: View {
    /// Sound hues in mix order. Empty draws only the track.
    let hues: [UInt32]
    let span: NightSpan
    /// "From", "Started": the word before the start time.
    let startWord: String
    /// 0...1 while the mix plays on a timer.
    var progress: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Canvas { context, size in
                draw(in: &context, size: size)
            }
            .frame(height: Theme.Size.bandDot)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    startLabel
                    Spacer(minLength: 0)
                    endLabel
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    startLabel
                    endLabel
                }
            }
            .font(Theme.Typeface.caption)
            .monospacedDigit()
        }
        .accessibilityHidden(true)
    }

    private var startLabel: some View {
        Text("\(startWord) \(NightSpan.clock(span.start))")
            .foregroundStyle(Theme.ink.secondary)
            .lineLimit(1)
    }

    private var endLabel: some View {
        Text(span.endText)
            .foregroundStyle(Theme.ink.secondary)
            .lineLimit(1)
    }

    private func draw(in context: inout GraphicsContext, size: CGSize) {
        let band = CGRect(x: 0, y: (size.height - Theme.Size.band) / 2, width: size.width, height: Theme.Size.band)
        let track = Capsule().path(in: band)
        context.fill(track, with: .color(Theme.hairline))
        guard !hues.isEmpty else { return }

        let light = GraphicsContext.Shading.linearGradient(
            Gradient(stops: stops),
            startPoint: CGPoint(x: band.minX, y: band.midY),
            endPoint: CGPoint(x: band.maxX, y: band.midY)
        )
        guard let progress else {
            context.fill(track, with: light)
            return
        }
        let split = band.width * min(1, max(0, progress))
        context.drawLayer { played in
            played.clip(to: Path(CGRect(x: band.minX, y: 0, width: split, height: size.height)))
            played.opacity = Theme.Tint.elapsed
            played.fill(track, with: light)
        }
        context.drawLayer { ahead in
            ahead.clip(to: Path(CGRect(x: split, y: 0, width: band.width - split, height: size.height)))
            ahead.fill(track, with: light)
        }
        let dot = Theme.Size.bandDot
        let x = min(max(split, dot / 2), size.width - dot / 2)
        context.fill(Circle().path(in: CGRect(x: x - dot / 2, y: 0, width: dot, height: dot)), with: .color(Theme.ink))
    }

    /// The hues spread over the part before the fade, then the last hue running out to nothing.
    private var stops: [Gradient.Stop] {
        let colors = hues.prefix(4).map { Color(hex: $0) }
        let fadeStart = 1 - span.fadeShare
        var stops = colors.enumerated().map { index, color in
            Gradient.Stop(color: color, location: colors.count > 1 ? fadeStart * Double(index) / Double(colors.count - 1) : 0)
        }
        guard let last = colors.last else { return stops }
        if colors.count == 1 { stops.append(Gradient.Stop(color: last, location: fadeStart)) }
        if span.end != nil { stops.append(Gradient.Stop(color: last.opacity(0), location: 1)) }
        return stops
    }
}
