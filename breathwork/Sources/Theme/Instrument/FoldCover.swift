import SwiftUI

/// A bellows of paper that is drawn over the page from both sides and meets in the middle. Closed it is
/// as flat as the next page, so the next page can take its place.
struct FoldCover: View, Animatable {
    /// 0 is open (nothing to see), 1 is closed.
    var closed: Double
    let color: Color

    nonisolated var animatableData: Double {
        get { closed }
        set { closed = newValue }
    }

    private static let panels = 6

    var body: some View {
        Canvas { context, size in
            let half = size.width / 2 * closed, width = half / Double(Self.panels)
            let depth = (1 - closed) * 0.45
            for panel in 0..<Self.panels {
                for left in [true, false] {
                    let near = Double(panel) * width, far = near + width + 0.5
                    let dip = panel.isMultiple(of: 2)
                    let inner = 14 * (1 - closed)
                    let x1 = left ? near : size.width - near, x2 = left ? far : size.width - far
                    let path = Path { path in
                        path.move(to: CGPoint(x: x1, y: dip ? -inner : inner))
                        path.addLine(to: CGPoint(x: x2, y: dip ? inner : -inner))
                        path.addLine(to: CGPoint(x: x2, y: size.height + (dip ? -inner : inner)))
                        path.addLine(to: CGPoint(x: x1, y: size.height + (dip ? inner : -inner)))
                        path.closeSubpath()
                    }
                    context.fill(path, with: .color(color))
                    context.fill(path, with: .color(dip == left ? .black.opacity(depth * 0.55) : .black.opacity(depth * 0.12)))
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(closed > 0)
        .accessibilityHidden(true)
    }
}
