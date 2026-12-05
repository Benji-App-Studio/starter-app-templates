import AVFoundation

/// The bundled clicker sound (`Sounds/clicker.wav`, made for this app), loaded once and ready to
/// play instantly. Plays alongside other audio and respects the silent switch.
final class ClickSound {
    private let player: AVAudioPlayer?

    init() {
        let url = Bundle.main.url(forResource: "clicker", withExtension: "wav")
        player = url.flatMap { try? AVAudioPlayer(contentsOf: $0) }
        player?.prepareToPlay()
    }

    func play() {
        guard let player else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        player.currentTime = 0
        player.play()
    }
}
