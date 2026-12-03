import AudioToolbox

/// Tiny built-in chimes for the moments that matter. No audio files: these are the system's own
/// sounds, so the template ships light. Swap in your own with `AudioServicesCreateSystemSoundID`.
enum SoundEffects {
    enum Effect {
        case done, burnt, purchase

        var id: SystemSoundID {
            switch self {
            case .done: 1025
            case .burnt: 1053
            case .purchase: 1057
            }
        }
    }

    static func play(_ effect: Effect, enabled: Bool) {
        guard enabled else { return }
        AudioServicesPlaySystemSound(effect.id)
    }
}
