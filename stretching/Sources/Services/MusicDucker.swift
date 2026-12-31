import AVFoundation

/// Turns your music down while Noa talks and gives it back a few seconds after her last line. Changing
/// the audio session can take a moment, so this works away from the main thread.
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
