import SwiftUI

/// A thick white capsule track with an accent fill that always shows a small nub, as on the
/// reference app's test runner.
struct ProgressTrack: View {
    let value: Double
    var tint: Color = Theme.accent

    var body: some View {
        GeometryReader { proxy in
            let nub = Theme.Size.progressTrack
            Capsule()
                .fill(Theme.card)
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
