import Foundation

/// Builds the 3D lookup table (`CIColorCubeWithColorSpace` data) for a film look.
nonisolated enum ColorCube {
    static let size = 33

    static func data(for look: FilmLook) -> Data {
        let n = size
        var values = [Float](repeating: 0, count: n * n * n * 4)
        var index = 0
        for b in 0..<n {
            for g in 0..<n {
                for r in 0..<n {
                    let out = map(
                        r: Double(r) / Double(n - 1),
                        g: Double(g) / Double(n - 1),
                        b: Double(b) / Double(n - 1),
                        look: look
                    )
                    values[index] = Float(out.0)
                    values[index + 1] = Float(out.1)
                    values[index + 2] = Float(out.2)
                    values[index + 3] = 1
                    index += 4
                }
            }
        }
        return values.withUnsafeBufferPointer { Data(buffer: $0) }
    }

    static func map(r: Double, g: Double, b: Double, look: FilmLook) -> (Double, Double, Double) {
        var r = r, g = g, b = b
        if look.mono {
            let l = luma(r, g, b)
            r = l; g = l; b = l
        }
        r = ToneCurve.value(look.red, at: r)
        g = ToneCurve.value(look.green, at: g)
        b = ToneCurve.value(look.blue, at: b)

        let l = luma(r, g, b)
        let shadow = (1 - l) * (1 - l)
        let highlight = l * l
        r += look.shadowTint.r * shadow + look.highlightTint.r * highlight
        g += look.shadowTint.g * shadow + look.highlightTint.g * highlight
        b += look.shadowTint.b * shadow + look.highlightTint.b * highlight

        let l2 = luma(r, g, b)
        r = l2 + (r - l2) * look.saturation
        g = l2 + (g - l2) * look.saturation
        b = l2 + (b - l2) * look.saturation
        return (clamp(r), clamp(g), clamp(b))
    }

    private static func luma(_ r: Double, _ g: Double, _ b: Double) -> Double {
        0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    private static func clamp(_ v: Double) -> Double { min(max(v, 0), 1) }
}
