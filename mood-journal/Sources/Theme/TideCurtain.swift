import SwiftUI

/// Water that rises over the whole screen and goes on up and away. The screen behind it changes while
/// it is covered. `progress` runs from 0 (below the screen) over 1 (covered) to 2 (gone). Under Reduce
/// Motion the screen fades to the page colour and back.
struct TideCurtain: View, Animatable {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    private static let layers: [(swell: Swell, delay: Double, color: Color)] = [
        (Swell(amplitude: 34, length: 520, speed: 1, phase: 0.4), 0, Theme.Tide.curtainBack),
        (Swell(amplitude: 42, length: 430, speed: -1.1, phase: 2.2), 0.1, Theme.Tide.curtainMiddle),
        (Swell(amplitude: 30, length: 600, speed: 0.9, phase: 4.1), 0.2, Theme.Tide.curtainFront),
    ]

    var body: some View {
        Group {
            if reduceMotion {
                Theme.paper.opacity(progress > 1 ? 2 - progress : progress)
            } else {
                water
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private var water: some View {
        Canvas { context, size in
            let reach = size.height + 160
            for layer in Self.layers {
                // Each sheet starts a little later and leaves a little later than the one behind it.
                let up = min(max((progress - layer.delay) / (1 - Self.layers[2].delay), 0), 1)
                let away = min(max((progress - 1 - (0.2 - layer.delay)) / (1 - Self.layers[2].delay), 0), 1)
                let top = size.height + 80 - reach * up
                let bottom = size.height + 80 - reach * away
                guard up > 0, away < 1 else { continue }
                let time = progress * 3.4
                var sheet = layer.swell.line(width: size.width, level: top, time: time, strength: 1)
                // The lower edge, walked back from right to left, so the sheet has a wave on both sides.
                var x = size.width
                while x >= 0 {
                    let lift = layer.swell.height(at: x + 180, time: time, strength: 1)
                    sheet.addLine(to: CGPoint(x: x, y: bottom - lift))
                    x -= 6
                }
                sheet.closeSubpath()
                context.fill(sheet, with: .linearGradient(Gradient(colors: [layer.color.mix(with: Theme.Tide.light, by: 0.35), layer.color]),
                                                          startPoint: CGPoint(x: 0, y: top - 40), endPoint: CGPoint(x: 0, y: top + size.height * 0.55)))
                let crest = layer.swell.line(width: size.width, level: top, time: time, strength: 1)
                context.stroke(crest, with: .color(Theme.Tide.light.opacity(0.7)), lineWidth: 2)
            }
        }
    }
}
