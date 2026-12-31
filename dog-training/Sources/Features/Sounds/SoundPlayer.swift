import AVFoundation
import Observation

/// Plays one soothing sound at a time through an audio engine, with an optional sleep timer that
/// fades it out. Keeps playing with the screen locked; the mini player sits above the tab bar.
@Observable
final class SoundPlayer {
    private(set) var current: SoothingSound?
    private(set) var isPlaying = false
    /// When the sleep timer stops the sound, nil when it plays until stopped.
    private(set) var endsAt: Date?
    /// The sleep timer's length, for the chips.
    private(set) var timerMinutes: Int?

    private let engine = AVAudioEngine()
    private var source: AVAudioSourceNode?
    private var timer: Task<Void, Never>?
    private var resumesAfterCall = false
    private var observers: [any NSObjectProtocol] = []

    /// Starts a sound. A sleep timer that runs goes on for the new one.
    func play(_ sound: SoothingSound) {
        stopEngine()
        watchSession()
        let format = engine.outputNode.inputFormat(forBus: 0)
        let generator = NoiseGenerator(sound: sound, sampleRate: format.sampleRate)
        let node = Self.makeSource(generator)
        let mono = AVAudioFormat(standardFormatWithSampleRate: format.sampleRate, channels: 1)
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: mono)
        engine.mainMixerNode.outputVolume = 1
        source = node
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            current = sound
            isPlaying = true
        } catch {
            stop()
        }
    }

    func toggle() {
        guard let current else { return }
        if isPlaying {
            pause()
        } else {
            // From the start: the speaker or the headphones may have changed in the meantime.
            play(current)
        }
    }

    private func pause() {
        engine.pause()
        isPlaying = false
    }

    func stop() {
        timer?.cancel()
        stopEngine()
        current = nil
        endsAt = nil
        timerMinutes = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        // Back to the quiet category, so the clicker obeys the silent switch again.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
    }

    /// Stops the sound after `minutes`, fading over the last few seconds. Nil clears the timer.
    func setTimer(minutes: Int?) {
        timer?.cancel()
        timerMinutes = minutes
        engine.mainMixerNode.outputVolume = 1
        guard let minutes else {
            endsAt = nil
            return
        }
        let end = Date.now.addingTimeInterval(TimeInterval(minutes * 60))
        endsAt = end
        timer = Task { [weak self] in
            try? await Task.sleep(for: .seconds(max(0, end.timeIntervalSinceNow - 5)))
            guard !Task.isCancelled, let self else { return }
            for step in stride(from: 1.0, through: 0, by: -0.1) {
                self.engine.mainMixerNode.outputVolume = Float(step)
                try? await Task.sleep(for: .milliseconds(500))
                if Task.isCancelled { return }
            }
            self.stop()
        }
    }

    /// A call or another app takes the sound away: the button shows it, and it comes back after a call.
    /// New headphones stop the engine, so it starts again. When headphones are taken out it pauses, so a
    /// quiet sound does not go on through the speaker.
    private func watchSession() {
        guard observers.isEmpty else { return }
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            let began = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.began.rawValue
            let options = AVAudioSession.InterruptionOptions(rawValue: note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0)
            MainActor.assumeIsolated { self?.interrupted(began: began, mayResume: options.contains(.shouldResume)) }
        })
        observers.append(center.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] note in
            let reason = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
            guard reason == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue else { return }
            MainActor.assumeIsolated { self?.pause() }
        })
        observers.append(center.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.isPlaying, let current = self.current else { return }
                self.play(current)
            }
        })
    }

    private func interrupted(began: Bool, mayResume: Bool) {
        if began {
            resumesAfterCall = isPlaying
            isPlaying = false
        } else {
            if resumesAfterCall, mayResume, let current { play(current) }
            resumesAfterCall = false
        }
    }

    /// Builds the render block outside the main actor: the audio thread calls it, so it must not
    /// inherit the app's default MainActor isolation.
    private nonisolated static func makeSource(_ generator: NoiseGenerator) -> AVAudioSourceNode {
        AVAudioSourceNode { _, _, frameCount, audioBufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                let sample = generator.next() * 0.5
                for buffer in buffers {
                    buffer.mData?.assumingMemoryBound(to: Float.self)[frame] = sample
                }
            }
            return noErr
        }
    }

    private func stopEngine() {
        engine.stop()
        if let source {
            engine.detach(source)
        }
        source = nil
        isPlaying = false
    }
}
