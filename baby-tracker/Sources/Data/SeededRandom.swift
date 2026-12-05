import Foundation

/// A tiny deterministic generator so sample data is the same on every load.
struct SeededRandom {
    private var state: UInt64

    init(seed: UInt64) { state = seed &* 0x9E37_79B9_7F4A_7C15 | 1 }

    mutating func next(in range: ClosedRange<Int>) -> Int {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        let span = UInt64(range.upperBound - range.lowerBound + 1)
        return range.lowerBound + Int(state % span)
    }
}
