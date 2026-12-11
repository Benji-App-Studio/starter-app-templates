import AVFoundation

/// One session for the whole app: the tuner listens while the metronome and chord player sound
/// through the speaker. Other audio keeps playing.
enum AudioSessionSetup {
    static func activate() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .measurement,
                                options: [.defaultToSpeaker, .mixWithOthers, .allowBluetoothA2DP])
        try session.setActive(true)
    }
}
