import Foundation

/// The pet's drawn poses. The first look has art for all of them; the others share the ones below.
/// Some poses also have a moving loop in `Resources/Motion`, named `pip-<look>-<pose>`.
enum Pose: String, CaseIterable, Sendable {
    case idle, wave, sleepy, happy, sad, baking, phone, cookie, mug, water, star, think, burnt

    var art: String { "pose-\(rawValue)" }

    func art(for skin: Skin) -> String {
        guard !skin.isDefault else { return art }
        return switch self {
        case .baking, .sleepy, .happy, .sad, .burnt: "\(skin.art)-\(rawValue)"
        case .wave, .cookie, .star: "\(skin.art)-\(Pose.happy.rawValue)"
        case .idle, .phone, .mug, .water, .think: skin.art
        }
    }

    /// The moving version of this pose, if there is one for the look.
    func loop(for skin: Skin) -> URL? {
        Bundle.main.url(forResource: "pip-\(skin.id)-\(rawValue)", withExtension: "mov")
    }
}
