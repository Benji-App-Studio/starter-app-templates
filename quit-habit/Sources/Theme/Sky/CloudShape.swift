import SwiftUI

/// A small cloud with a flat base, built from round puffs. Three variants, so a sky does not repeat.
nonisolated struct CloudShape: Shape {
    var variant = 0

    /// Puffs in a unit box: centre x, centre y and radius, all as a share of the width.
    private static let puffs: [[(x: CGFloat, y: CGFloat, radius: CGFloat)]] = [
        [(0.19, 0.40, 0.14), (0.39, 0.27, 0.21), (0.62, 0.31, 0.17), (0.81, 0.41, 0.13)],
        [(0.18, 0.42, 0.12), (0.34, 0.33, 0.16), (0.57, 0.25, 0.22), (0.80, 0.39, 0.15)],
        [(0.24, 0.38, 0.16), (0.50, 0.26, 0.20), (0.76, 0.37, 0.17)],
    ]
    /// Height as a share of the width.
    static let ratio: CGFloat = 0.55

    /// The unions are worked out once; drawing only scales them.
    private static let units: [Path] = puffs.map { group in
        var path = Path(roundedRect: CGRect(x: 0.05, y: 0.34, width: 0.90, height: 0.21), cornerRadius: 0.105)
        for puff in group {
            path = path.union(Path(ellipseIn: CGRect(x: puff.x - puff.radius, y: puff.y - puff.radius,
                                                    width: puff.radius * 2, height: puff.radius * 2)))
        }
        return path
    }

    func path(in rect: CGRect) -> Path {
        Self.units[variant % Self.units.count]
            .applying(CGAffineTransform(translationX: rect.minX, y: rect.minY).scaledBy(x: rect.width, y: rect.width))
    }
}
