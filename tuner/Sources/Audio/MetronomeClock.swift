import AVFoundation
import os

/// The metronome's sound, made sample by sample in an `AVAudioSourceNode`, so every click lands
/// exactly on time however busy the screen is. The screen reads the current beat from `position`.
nonisolated final class MetronomeClock: @unchecked Sendable {
    struct Settings: Sendable, Equatable {
        var bpm: Double = 120
        var beatsPerBar = 4
        /// Clicks per beat: 1 quarter notes, 2 eighths, 3 triplets, 4 sixteenths.
        var subdivision = 1
        var accentsDownbeat = true
        var volume: Float = 0.8
    }

    struct Position: Sendable, Equatable {
        var beat = 0
        var tick = 0
        var isRunning = false
    }

    private struct State {
        var settings = Settings()
        var running = false
        var sampleIndex: Int64 = 0
        /// Samples left in the click being played, and which kind.
        var clickRemaining = 0
        var clickLength = 0
        var clickFrequency: Double = 0
        var clickGain: Float = 0
        var clickPhase: Double = 0
        var lastTick: Int64 = -1
        var position = Position()
    }

    private let state = OSAllocatedUnfairLock(initialState: State())
    let sampleRate: Double

    init(sampleRate: Double) {
        self.sampleRate = sampleRate
    }

    func update(_ settings: Settings) {
        state.withLock { $0.settings = settings }
    }

    func start() {
        state.withLock {
            $0.running = true
            $0.sampleIndex = 0
            $0.lastTick = -1
            $0.clickRemaining = 0
            $0.position = Position(beat: 0, tick: 0, isRunning: true)
        }
    }

    func stop() {
        state.withLock {
            $0.running = false
            $0.position.isRunning = false
        }
    }

    var position: Position {
        state.withLock { $0.position }
    }

    /// Fills one render buffer. Called on the audio render thread.
    /// `withLockUnchecked` because the buffer pointer is not Sendable; it never leaves this call.
    func render(frames: Int, into buffers: UnsafeMutableAudioBufferListPointer) {
        state.withLockUnchecked { state in
            let samplesPerTick = sampleRate * 60 / state.settings.bpm / Double(max(1, state.settings.subdivision))
            for frame in 0..<frames {
                var value: Float = 0
                if state.running {
                    let tick = Int64(Double(state.sampleIndex) / samplesPerTick)
                    if tick != state.lastTick {
                        state.lastTick = tick
                        let subdivision = Int64(max(1, state.settings.subdivision))
                        let beat = Int(tick / subdivision)
                        let isBeat = tick % subdivision == 0
                        let isDownbeat = isBeat && beat % max(1, state.settings.beatsPerBar) == 0
                        state.clickFrequency = isDownbeat && state.settings.accentsDownbeat ? 1760 : (isBeat ? 1175 : 880)
                        state.clickGain = isBeat ? 1 : 0.45
                        state.clickLength = Int(sampleRate * 0.035)
                        state.clickRemaining = state.clickLength
                        state.clickPhase = 0
                        state.position = Position(beat: beat, tick: Int(tick), isRunning: true)
                    }
                    if state.clickRemaining > 0 {
                        let progress = 1 - Double(state.clickRemaining) / Double(state.clickLength)
                        let envelope = Float(exp(-progress * 6))
                        value = Float(sin(state.clickPhase)) * envelope * state.clickGain * state.settings.volume * 0.7
                        state.clickPhase += 2 * Double.pi * state.clickFrequency / sampleRate
                        state.clickRemaining -= 1
                    }
                    state.sampleIndex += 1
                }
                for buffer in buffers {
                    buffer.mData?.assumingMemoryBound(to: Float.self)[frame] = value
                }
            }
        }
    }
}
