import Foundation

/// The last `size` samples from the microphone, filled on the audio tap's thread only. Each new
/// buffer slides the window, then the whole window is analysed.
nonisolated final class SampleWindow: @unchecked Sendable {
    private var samples: [Float]

    init(size: Int) {
        samples = [Float](repeating: 0, count: size)
    }

    func append(_ pointer: UnsafePointer<Float>, count: Int) -> [Float] {
        let size = samples.count
        if count >= size {
            samples = Array(UnsafeBufferPointer(start: pointer + (count - size), count: size))
        } else {
            samples.removeFirst(count)
            samples.append(contentsOf: UnsafeBufferPointer(start: pointer, count: count))
        }
        return samples
    }
}
