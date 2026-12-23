import Foundation

/// Pip's poses. Each case has a `pip-*` image set in the asset catalog.
enum MascotPose: String, CaseIterable, Sendable {
    case wave, cheer, think, sleep, bell, trophy, blocks, thumbsUp, clipboard

    var assetName: String { "pip-\(rawValue)" }
}
