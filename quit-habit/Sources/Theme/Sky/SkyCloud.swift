import CoreGraphics

/// One cloud of the drawn sky. `x` and `y` are shares of the scene; `depth` sets how fast it moves when
/// the wind blows (0 far, 1 near). A cloud is there while the haze is above `threshold`: when the sky
/// clears it is blown off to its own side.
nonisolated struct SkyCloud: Sendable {
    let x: Double
    let y: Double
    let width: Double
    let depth: Double
    let variant: Int
    let threshold: Double

    static let all: [SkyCloud] = [
        SkyCloud(x: 0.82, y: 0.11, width: 0.32, depth: 0.55, variant: 0, threshold: 0.02),
        SkyCloud(x: 0.16, y: 0.25, width: 0.24, depth: 0.35, variant: 1, threshold: 0.10),
        SkyCloud(x: 0.86, y: 0.37, width: 0.22, depth: 0.30, variant: 2, threshold: 0.18),
        SkyCloud(x: 0.40, y: 0.07, width: 0.20, depth: 0.20, variant: 2, threshold: 0.28),
        SkyCloud(x: 0.08, y: 0.45, width: 0.34, depth: 0.70, variant: 0, threshold: 0.38),
        SkyCloud(x: 0.62, y: 0.22, width: 0.42, depth: 0.80, variant: 1, threshold: 0.48),
        SkyCloud(x: 0.34, y: 0.36, width: 0.46, depth: 0.90, variant: 0, threshold: 0.58),
        SkyCloud(x: 0.94, y: 0.24, width: 0.50, depth: 0.95, variant: 2, threshold: 0.68),
        SkyCloud(x: 0.20, y: 0.13, width: 0.54, depth: 1.00, variant: 1, threshold: 0.76),
        SkyCloud(x: 0.66, y: 0.46, width: 0.56, depth: 1.00, variant: 0, threshold: 0.84),
    ]
}
