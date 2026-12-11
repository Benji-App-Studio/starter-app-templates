import Foundation

/// The colour science of one film stock, as plain numbers. `ColorCube` turns the colour part into a
/// 3D lookup table; grain, vignette and bloom are applied by `FilmEngine` on top.
nonisolated struct FilmLook: Sendable, Hashable {
    /// Tone curves per channel: outputs at inputs 0, 0.25, 0.5, 0.75 and 1.
    var red: [Double] = ToneCurve.identity
    var green: [Double] = ToneCurve.identity
    var blue: [Double] = ToneCurve.identity
    /// Saturation around luminance. 1 leaves colour as it is.
    var saturation: Double = 1
    /// Added to the shadows, fading out towards the highlights.
    var shadowTint: FilmTint = .none
    /// Added to the highlights, fading out towards the shadows.
    var highlightTint: FilmTint = .none
    /// Converts to black and white before the curves, so the curves can tone it (sepia, selenium).
    var mono = false
    /// 0...1.
    var grain: Double = 0.25
    /// 0...1.
    var vignette: Double = 0.2
    /// Highlight glow, 0...1.
    var bloom: Double = 0

    static let identity = FilmLook(grain: 0, vignette: 0)
}
