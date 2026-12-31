import SwiftUI

extension View {
    /// The parts of a new page come up one after another, the first one first. With Reduce Motion on
    /// they fade in together.
    func risesIn(_ place: Int = 0) -> some View {
        modifier(RisesIn(place: place))
    }
}

private struct RisesIn: ViewModifier {
    let place: Int
    @State private var isHere = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(isHere ? 1 : 0)
            .offset(y: isHere || reduceMotion ? 0 : 36)
            .onAppear {
                withAnimation(reduceMotion ? Motion.step : Motion.rise.delay(0.1 + Double(min(place, 10)) * 0.045)) { isHere = true }
            }
    }
}
