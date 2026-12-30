import SwiftUI

/// A thick capsule track with a fill that always shows a small nub: the test runner and the plant.
struct ProgressTrack: View {
    let value: Double
    var tint: Color = Theme.accent
    /// The empty track: white on paper; pass a fill when it sits on a card.
    var track: Color = Theme.card

    var body: some View {
        GeometryReader { proxy in
            let nub = Theme.Size.progressTrack
            Capsule()
                .fill(track)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(tint)
                        .frame(width: max(nub, proxy.size.width * min(max(value, 0), 1)))
                }
        }
        .frame(height: Theme.Size.progressTrack)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int(min(max(value, 0), 1) * 100)) percent")
    }
}
