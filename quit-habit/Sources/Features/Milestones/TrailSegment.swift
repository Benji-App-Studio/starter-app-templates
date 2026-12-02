import SwiftUI

/// A stretch of the trail line that fills from the top.
struct TrailSegment: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let fill: Double

    var body: some View {
        Rectangle()
            .fill(Theme.sunken)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Theme.accent)
                    .scaleEffect(y: min(1, max(0, fill)), anchor: .top)
                    .animation(reduceMotion ? nil : Motion.fill, value: fill)
            }
            .frame(width: Theme.Size.trailLine)
            .frame(maxHeight: .infinity)
    }
}
