import SwiftUI

/// Draws a line chart from its first point to its last when it comes on screen. The axes stand.
private struct PlotSweep: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    func body(content: Content) -> some View {
        content
            .mask(alignment: .leading) {
                Rectangle()
                    // The latest point is half outside the plot.
                    .padding(-Theme.Spacing.sm)
                    .scaleEffect(x: drawn || reduceMotion ? 1 : 0, anchor: .leading)
            }
            .onScrollVisibilityChange(threshold: 0.4) { isVisible in
                guard isVisible, !drawn else { return }
                withAnimation(Motion.draw) { drawn = true }
            }
    }
}

extension View {
    /// For `chartPlotStyle`: the plot is drawn from left to right the first time it is seen.
    func plotSweep() -> some View {
        modifier(PlotSweep())
    }
}
