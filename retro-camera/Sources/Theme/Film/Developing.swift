import SwiftUI

/// A print in the tray: blank paper at 0, then pale grey shapes, then the full picture at 1.
struct Developing: ViewModifier, Animatable {
    var progress: Double

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        content
            .saturation(ramp(from: 0.4, to: 1))
            .contrast(0.45 + 0.55 * ramp(from: 0.2, to: 1))
            .brightness(0.28 * (1 - ramp(from: 0.2, to: 1)))
            .opacity(ramp(from: 0, to: 0.55))
            .background(Theme.Darkroom.paper.opacity(progress < 1 ? 1 : 0))
    }

    private func ramp(from start: Double, to end: Double) -> Double {
        min(max((progress - start) / (end - start), 0), 1)
    }
}
