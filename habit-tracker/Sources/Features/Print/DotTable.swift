import Foundation

/// Every dot of one picture, worked out once from the icon's own pixels and then kept. The three
/// inks lie on grids at different angles, as on a real print, so they never fall into stripes.
nonisolated struct DotTable: Sendable {
    /// The ink behind the picture.
    var ground: [InkDot] = []
    /// The picture's own ink.
    var picture: [InkDot] = []
    /// The dark outline.
    var line: [InkDot] = []

    /// Dots across a sheet for the two wide inks, and for the finer outline.
    private static let pitch = 1.0 / 41
    private static let linePitch = 1.0 / 66

    init(icon: IconPixels, layout: PrintLayout) {
        func light(_ x: Double, _ y: Double) -> Double? {
            for place in layout.places {
                let u = (x - place.x) / layout.pictureSize + 0.5
                let v = (y - place.y) / layout.pictureSize + 0.5
                if let light = icon.light(u, v) { return light }
            }
            return nil
        }

        Self.walk(angle: 75, pitch: Self.pitch) { x, y, order in
            guard light(x, y) == nil else { return }
            let amount = layout.ground(x: x, y: y)
            guard amount > 0.03 else { return }
            ground.append(InkDot(x: Float(x), y: Float(y), radius: Float(Self.pitch * 0.66 * amount.squareRoot()), order: order))
        }
        Self.walk(angle: 15, pitch: Self.pitch) { x, y, order in
            guard let light = light(x, y) else { return }
            let amount = min(1, (1 - light) * 1.25 + 0.14)
            picture.append(InkDot(x: Float(x), y: Float(y), radius: Float(Self.pitch * 0.74 * amount.squareRoot()), order: order))
        }
        Self.walk(angle: 45, pitch: Self.linePitch) { x, y, order in
            guard let light = light(x, y) else { return }
            let amount = max(0, min(1, (0.58 - light) * 3.4))
            guard amount > 0.05 else { return }
            // A hair to the right and down: the small slip every hand print has.
            line.append(InkDot(x: Float(x + 0.003), y: Float(y + 0.002), radius: Float(Self.linePitch * 0.74 * amount.squareRoot()), order: order))
        }
    }

    /// Visits a turned grid over the sheet. The order comes from the R2 sequence: any part of the days
    /// is spread evenly, so a sheet with five days on it is a light print and not a broken one.
    private static func walk(angle: Double, pitch: Double, visit: (Double, Double, Float) -> Void) {
        let turn = angle * .pi / 180
        let (c, s) = (cos(turn), sin(turn))
        let reach = Int(0.75 / pitch)
        for i in -reach...reach {
            for j in -reach...reach {
                let x = 0.5 + (Double(i) * c - Double(j) * s) * pitch
                let y = 0.5 + (Double(i) * s + Double(j) * c) * pitch
                guard x > -pitch / 2, x < 1 + pitch / 2, y > -pitch / 2, y < 1 + pitch / 2 else { continue }
                let spread = Double(i) * 0.7548776662466927 + Double(j) * 0.5698402909980532
                visit(x, y, Float(spread - spread.rounded(.down)))
            }
        }
    }
}
