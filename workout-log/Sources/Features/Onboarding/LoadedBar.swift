import SwiftUI

/// A barbell seen from the front. `load` runs from 0 (an empty bar) to 1: three plates slide on from
/// each end, the biggest first, and the collars close last.
struct LoadedBar: View, Animatable {
    var load: Double

    var animatableData: Double {
        get { load }
        set { load = newValue }
    }

    /// Height as a share of the view, width in points, colour; from the middle outwards.
    private static let plates: [(height: CGFloat, width: CGFloat, color: Color)] = [
        (1, 24, Theme.accent), (0.78, 20, Theme.select), (0.56, 16, Theme.gold),
    ]
    private static let collar = CGSize(width: 10, height: 26)
    private static let shaft: CGFloat = 10
    private static let gap: CGFloat = 3

    var body: some View {
        Canvas { context, size in
            let middle = size.height / 2
            let bar = CGRect(x: 0, y: middle - Self.shaft / 2, width: size.width, height: Self.shaft)
            context.fill(Path(roundedRect: bar, cornerRadius: Self.shaft / 2), with: .color(Theme.muted))
            // Where the sleeve starts: the plates stop against this shoulder.
            let shoulder = size.width * 0.27
            for side in [false, true] {
                var half = context
                if side {
                    half.translateBy(x: size.width, y: 0)
                    half.scaleBy(x: -1, y: 1)
                }
                fill(CGRect(x: shoulder, y: middle - 13, width: 8, height: 26), Theme.muted, in: half)
                var x = shoulder - Self.gap
                for (index, plate) in Self.plates.enumerated() {
                    x -= plate.width
                    let height = size.height * plate.height
                    let way = arrival(of: index) * (x + plate.width + 40)
                    fill(CGRect(x: x - way, y: middle - height / 2, width: plate.width, height: height), plate.color, in: half)
                    x -= Self.gap
                }
                let way = arrival(of: Self.plates.count) * (x + Self.collar.width + 40)
                fill(CGRect(x: x - Self.collar.width - way, y: middle - Self.collar.height / 2,
                            width: Self.collar.width, height: Self.collar.height), Theme.ink, in: half)
            }
        }
        .accessibilityHidden(true)
    }

    private func fill(_ rect: CGRect, _ color: Color, in context: GraphicsContext) {
        context.fill(Path(roundedRect: rect, cornerRadius: 5), with: .color(color))
        let shine = CGRect(x: rect.minX + rect.width * 0.62, y: rect.minY + 5, width: rect.width * 0.18, height: rect.height - 10)
        context.fill(Path(roundedRect: shine, cornerRadius: 2), with: .color(.white.opacity(Theme.Opacity.tint)))
    }

    /// 1 while the piece is still off the end of the bar, 0 when it sits. Each has a quarter of the hold.
    private func arrival(of index: Int) -> Double {
        let share = 1 / Double(Self.plates.count + 1)
        let t = min(max((load - Double(index) * share) / share, 0), 1)
        return pow(1 - t, 2.4)
    }
}
