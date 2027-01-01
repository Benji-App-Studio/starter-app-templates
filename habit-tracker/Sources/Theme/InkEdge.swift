import SwiftUI

/// Shows a view behind a soft vertical edge that travels over it, as if a roller put it there.
struct InkEdge: ViewModifier, Animatable {
    /// 0 is not there, 1 is all there.
    var shown: Double
    /// A view that leaves is taken from its left side on.
    var leaving = false

    nonisolated var animatableData: Double {
        get { shown }
        set { shown = newValue }
    }

    func body(content: Content) -> some View {
        content.mask {
            GeometryReader { proxy in
                let soft = 0.18
                let edge = leaving ? (1 - shown) * (1 + soft) - soft : shown * (1 + soft) - soft
                LinearGradient(
                    stops: [
                        .init(color: leaving ? .clear : .black, location: max(0, min(1, edge))),
                        .init(color: leaving ? .black : .clear, location: max(0, min(1, edge + soft))),
                    ],
                    startPoint: .leading, endPoint: .trailing
                )
                // Room for descenders and shadows, which reach past the frame.
                .frame(width: proxy.size.width + 24, height: proxy.size.height + 24)
                .offset(x: -12, y: -12)
            }
        }
    }
}
