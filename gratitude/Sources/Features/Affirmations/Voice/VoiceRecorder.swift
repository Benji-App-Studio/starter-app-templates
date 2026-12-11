import AVFoundation
import Observation

/// Records up to 15 seconds of the person's voice reading an affirmation, on the device.
@Observable
final class VoiceRecorder {
    static let limit: TimeInterval = 15

    private(set) var isRecording = false
    private(set) var elapsed: TimeInterval = 0
    /// Microphone access was refused; the editor explains how to turn it on.
    private(set) var isDenied = false

    private var recorder: AVAudioRecorder?
    private var ticker: Task<Void, Never>?

    /// Starts a new recording and returns its file name, or nil when it could not start.
    func start() async -> String? {
        guard await AVAudioApplication.requestRecordPermission() else {
            isDenied = true
            return nil
        }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            let name = "\(UUID().uuidString).m4a"
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            ]
            let recorder = try AVAudioRecorder(url: VoiceStore.url(name), settings: settings)
            guard recorder.record(forDuration: Self.limit) else { return nil }
            self.recorder = recorder
            isRecording = true
            elapsed = 0
            ticker = Task { [weak self] in
                while let self, !Task.isCancelled, let recorder = self.recorder, recorder.isRecording {
                    self.elapsed = min(recorder.currentTime, Self.limit)
                    try? await Task.sleep(for: .milliseconds(100))
                }
                self?.finish()
            }
            return name
        } catch {
            return nil
        }
    }

    func stop() {
        recorder?.stop()
        finish()
    }

    private func finish() {
        ticker?.cancel()
        ticker = nil
        recorder = nil
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
