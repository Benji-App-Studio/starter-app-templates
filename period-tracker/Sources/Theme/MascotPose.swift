import Foundation

enum MascotPose: String, CaseIterable, Sendable {
    case welcome, calendar, cozy, sleep, cheer, bell, read, heart, think, gift, yoga, shield
    /// Larger scenes with props, for the yes/no questions in onboarding.
    case planner, surprised, snuggle, care

    var assetName: String { "posy-\(rawValue)" }
}
