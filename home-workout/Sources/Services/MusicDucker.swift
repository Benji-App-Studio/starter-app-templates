import AVFoundation

/// Turns other audio down while the coach talks and gives it back a few seconds after the last
/// line. It works off the main thread, because changing the audio session can take a moment.
actor MusicDucker {
    private var isDucked = false
    private var giveBack: Task<Void, Never>?

    func duck() {
        giveBack?.cancel()
        giveBack = nil
        guard !isDucked else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .voicePrompt, options: [.duckOthers, .mixWithOthers])
        try? session.setActive(true)
        isDucked = true
    }

    /// Waits a little first, so the music does not go up and down between two lines.
    func release() {
        guard isDucked else { return }
        giveBack?.cancel()
        giveBack = Task {
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            isDucked = false
        }
    }
}
