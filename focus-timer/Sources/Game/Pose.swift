import Foundation

/// The pet's drawn poses (default skin). Each names an image in the asset catalog.
enum Pose: String, CaseIterable, Sendable {
    case idle, wave, sleepy, happy, sad, baking, phone, cookie, mug, water, star, think, burnt

    var art: String { "pose-\(rawValue)" }
}
