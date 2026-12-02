import SwiftUI

/// A ruled line that fills from the left with how much of a limit is used.
struct RuleMeter: View {
    let progress: Double
    let color: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Capsule()
            .fill(Theme.track)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(color)
                    .scaleEffect(x: min(1, max(0, progress)), y: 1, anchor: .leading)
            }
            .frame(height: Theme.Stroke.meter)
            .animation(reduceMotion ? nil : Motion.count, value: progress)
            .accessibilityHidden(true)
    }
}
