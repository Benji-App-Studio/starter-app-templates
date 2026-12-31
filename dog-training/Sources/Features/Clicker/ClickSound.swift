import AVFoundation

/// The bundled clicker sound (`Sounds/clicker.wav`, made for this app), loaded once and ready to
/// play instantly. Plays alongside other audio and respects the silent switch, but leaves the audio
/// session alone while a calming sound uses it.
final class ClickSound {
    private let player: AVAudioPlayer?

    init() {
        let url = Bundle.main.url(forResource: "clicker", withExtension: "wav")
        player = url.flatMap { try? AVAudioPlayer(contentsOf: $0) }
        player?.prepareToPlay()
    }

    func play() {
        guard let player else { return }
        let session = AVAudioSession.sharedInstance()
        if session.category != .playback { try? session.setCategory(.ambient, options: [.mixWithOthers]) }
        player.currentTime = 0
        player.play()
    }
}
