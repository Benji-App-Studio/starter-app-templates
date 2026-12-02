import SwiftUI

/// A short capsule filled to a day's share of its goal.
struct LevelTrack: View {
    let fraction: Double
    let reached: Bool

    var body: some View {
        Capsule()
            .fill(Theme.hairline)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(reached ? Theme.accent : Theme.water)
                    .frame(width: Theme.Size.dayTrack.width * fraction)
            }
            .frame(width: Theme.Size.dayTrack.width, height: Theme.Size.dayTrack.height)
            .accessibilityHidden(true)
    }
}
