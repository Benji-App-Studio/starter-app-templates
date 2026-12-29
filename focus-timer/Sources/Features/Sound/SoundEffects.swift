import AVFoundation

/// The short sounds for the moments that matter. The files are in `Resources/Sounds`; swap any of
/// them for your own with the same name. They mix with the person's music and follow the ring switch.
enum SoundEffects {
    enum Effect: String {
        case done, burnt, buy, place

        var volume: Float {
            switch self {
            case .done, .buy: 0.7
            case .burnt: 0.6
            case .place: 0.5
            }
        }
    }

    private static var players: [Effect: AVAudioPlayer] = [:]

    static func play(_ effect: Effect, enabled: Bool) {
        guard enabled else { return }
        if players[effect] == nil, let url = Bundle.main.url(forResource: effect.rawValue, withExtension: "caf") {
            players[effect] = try? AVAudioPlayer(contentsOf: url)
        }
        guard let player = players[effect] else { return }
        player.volume = effect.volume
        player.currentTime = 0
        player.play()
    }
}
