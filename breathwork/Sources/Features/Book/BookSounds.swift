import AVFoundation

/// The small sound of a hole going through the card. It follows the silent switch of the iPhone.
enum BookSounds {
    private static let player = Bundle.main.url(forResource: "punch", withExtension: "m4a").flatMap { try? AVAudioPlayer(contentsOf: $0) }

    static func punch() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        player?.play()
    }
}
