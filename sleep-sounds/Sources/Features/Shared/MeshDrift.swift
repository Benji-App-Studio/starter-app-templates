import Foundation
import simd

/// Where the nine points of the 3×3 mesh sit at a moment in time. Corners stay put, edge points
/// slide along their edge and the centre wanders, each on its own slow sine, so the light shifts
/// without ever repeating in an obvious way.
enum MeshDrift {
    static func points(time: TimeInterval) -> [SIMD2<Float>] {
        let w = 2 * Double.pi / Motion.meshPeriod
        func wave(_ speed: Double, _ phase: Double) -> Float {
            Float(sin(time * w * speed + phase))
        }
        return [
            [0, 0], [0.5 + 0.14 * wave(1.0, 0), 0], [1, 0],
            [0, 0.42 + 0.1 * wave(0.8, 1.3)], [0.5 + 0.13 * wave(0.7, 2.1), 0.44 + 0.09 * wave(0.9, 0.4)], [1, 0.46 + 0.1 * wave(0.6, 3.0)],
            [0, 1], [0.5 + 0.12 * wave(0.5, 4.2), 1], [1, 1],
        ]
    }
}
