import SwiftUI

/// The painted places Biscuit lives in. Each is one wide picture with a floor, `scene-*` in the asset
/// catalog, with an evening version for dark mode.
enum SceneArt: String, Hashable {
    case home, park, bath, night

    var assetName: String { "scene-\(rawValue)" }

    /// Width over height.
    var shape: CGFloat {
        switch self {
        case .home, .park: 2500.0 / 1061.0
        case .bath, .night: 1500.0 / 1120.0
        }
    }

    /// The line on the floor where Biscuit's paws go, from the top of the picture.
    var floor: CGFloat {
        switch self {
        case .home: 0.84
        case .park: 0.865
        case .bath: 0.865
        case .night: 0.85
        }
    }
}
