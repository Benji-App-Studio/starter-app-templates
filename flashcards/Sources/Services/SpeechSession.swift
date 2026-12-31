import AVFoundation

/// The audio session while a card is read aloud: it plays with the silent switch on, because the person
/// asked to hear the word, and turns other audio down until the last word. Works off the main thread,
/// because changing the session can take a moment.
actor SpeechSession {
    private var isActive = false
    private var giveBack: Task<Void, Never>?

    func begin() {
        giveBack?.cancel()
        giveBack = nil
        guard !isActive else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
        try? session.setActive(true)
        isActive = true
    }

    /// Waits a little first, so music does not go up and down between two cards.
    func end() {
        guard isActive else { return }
        giveBack?.cancel()
        giveBack = Task {
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            isActive = false
        }
    }
}
