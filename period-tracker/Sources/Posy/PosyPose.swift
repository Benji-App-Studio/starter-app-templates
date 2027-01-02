import Foundation

/// The moving pictures of Posy: `Resources/Motion/posy-<name>.mov`, and the first frame of each as an image.
enum PosyPose: String, CaseIterable, Sendable {
    case welcome, cozy, sleep
    case child, bound, knees, catcow, side, twist, legs, reach, chair

    var image: String { "posy-\(rawValue)" }
    var clip: URL? { Bundle.main.url(forResource: image, withExtension: "mov") ?? Bundle.main.url(forResource: image, withExtension: "mov", subdirectory: "Motion") }
}
