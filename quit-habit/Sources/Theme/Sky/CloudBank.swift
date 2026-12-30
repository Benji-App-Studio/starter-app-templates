import SwiftUI

/// Banks of cloud that roll in from both sides, close over the screen and part again. The screen
/// behind changes while it is covered; when it changes from day to night, the clouds turn with it.
/// `progress` runs from 0 (open) over 1 (covered) to 2 (open again). Under Reduce Motion the screen
/// fades to the cloud colour and back.
struct CloudBank: View {
    @Environment(\.colorScheme) private var colorScheme
    let progress: Double
    /// 0 in the light look, 1 in the dark one. Nil until the first frame, which takes the look as it is.
    @State private var night: Double?

    var body: some View {
        CloudBankDrawing(progress: progress, night: night ?? scheme)
            .ignoresSafeArea()
            .accessibilityHidden(true)
            .onAppear { night = scheme }
            .onChange(of: colorScheme) { withAnimation(Motion.fill) { night = scheme } }
    }

    private var scheme: Double { colorScheme == .dark ? 1 : 0 }
}

private struct CloudBankDrawing: View, Animatable {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var progress: Double
    var night: Double

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(progress, night) }
        set { (progress, night) = (newValue.first, newValue.second) }
    }

    private static let layers: [(delay: Double, puff: Double, color: Color)] = [
        (0, 0.17, Theme.Sky.bankBack), (0.12, 0.14, Theme.Sky.bankMiddle), (0.24, 0.16, Theme.Sky.bankFront),
    ]

    var body: some View {
        if reduceMotion {
            tone(Theme.Sky.bankFront).opacity(progress > 1 ? 2 - progress : progress)
        } else {
            banks
        }
    }

    /// A colour between its light and its dark look.
    private func tone(_ color: Color) -> Color {
        var light = EnvironmentValues()
        light.colorScheme = .light
        var dark = EnvironmentValues()
        dark.colorScheme = .dark
        return Color(color.resolve(in: light)).mix(with: Color(color.resolve(in: dark)), by: night)
    }

    private var banks: some View {
        Canvas { context, size in
            let last = Self.layers[Self.layers.count - 1].delay
            for (index, layer) in Self.layers.enumerated() {
                let color = tone(layer.color)
                // On the way out the front cloud leaves first, so the ones behind are seen again.
                let closing = min(1, max(0, (progress - layer.delay) / (1 - last)))
                let opening = min(1, max(0, (progress - 1 - (last - layer.delay)) / (1 - last)))
                let cover = closing - opening
                guard cover > 0 else { continue }
                for side in [-1.0, 1.0] {
                    // Two fills: the wall and its puffs turn in different directions, and one path would leave holes.
                    let bank = bank(side: side, cover: cover, puff: layer.puff, seed: index, size: size)
                    context.fill(bank.wall, with: .color(color))
                    context.fill(bank.puffs, with: .color(color))
                }
            }
        }
    }

    /// One side: a wall that reaches past the middle when covered, with puffs down its edge. The edge
    /// leans, so the two sides meet like clouds and not like doors.
    private func bank(side: Double, cover: Double, puff: Double, seed: Int, size: CGSize) -> (wall: Path, puffs: Path) {
        let radius = size.width * puff * 1.6
        let reach = (size.width * 0.5 + radius * 2.2) * cover - radius * 1.4
        let count = Int((size.height / (radius * 0.85)).rounded(.up)) + 2
        func edge(_ y: Double) -> Double {
            let lean = sin(y / size.height * 2.4 * .pi + Double(seed) * 1.7 + side) * size.width * 0.10
            let inset = reach + lean * (0.5 + 0.5 * cover)
            return side < 0 ? inset : size.width - inset
        }
        var wall = Path()
        var puffs = Path()
        let outer = side < 0 ? -radius * 2 : size.width + radius * 2
        wall.move(to: CGPoint(x: outer, y: -radius))
        for step in 0...count {
            let y = Double(step) * radius * 0.85 - radius * 0.5
            wall.addLine(to: CGPoint(x: edge(y), y: y))
        }
        wall.addLine(to: CGPoint(x: outer, y: size.height + radius))
        wall.closeSubpath()
        for step in 0...count {
            let y = Double(step) * radius * 0.85 - radius * 0.5
            let swell = radius * (0.78 + 0.26 * sin(Double(step * 2 + seed) * 1.9))
            puffs.addEllipse(in: CGRect(x: edge(y) - swell, y: y - swell, width: swell * 2, height: swell * 2))
        }
        return (wall, puffs)
    }
}
