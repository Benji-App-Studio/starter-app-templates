import Foundation

/// A smooth curve through five evenly spaced points (inputs 0, 0.25, 0.5, 0.75, 1).
nonisolated enum ToneCurve {
    static let identity: [Double] = [0, 0.25, 0.5, 0.75, 1]

    /// Monotone cubic interpolation, so a curve never overshoots between its points.
    static func value(_ points: [Double], at x: Double) -> Double {
        let n = points.count - 1
        let t = min(max(x, 0), 1) * Double(n)
        let i = min(Int(t), n - 1)
        let f = t - Double(i)
        let p0 = points[i], p1 = points[i + 1]
        let m0 = slope(points, i), m1 = slope(points, i + 1)
        let f2 = f * f, f3 = f2 * f
        let h00 = 2 * f3 - 3 * f2 + 1
        let h10 = f3 - 2 * f2 + f
        let h01 = -2 * f3 + 3 * f2
        let h11 = f3 - f2
        return h00 * p0 + h10 * m0 + h01 * p1 + h11 * m1
    }

    private static func slope(_ p: [Double], _ i: Int) -> Double {
        let n = p.count - 1
        if i == 0 { return p[1] - p[0] }
        if i == n { return p[n] - p[n - 1] }
        let left = p[i] - p[i - 1], right = p[i + 1] - p[i]
        if left * right <= 0 { return 0 }
        return 2 / (1 / left + 1 / right)
    }
}
