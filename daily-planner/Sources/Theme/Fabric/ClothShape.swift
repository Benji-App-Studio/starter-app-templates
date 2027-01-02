import SwiftUI

/// A cloth held by two pegs. Its top edge hangs a little between and beside the pegs, its sides lean
/// with the wind, and its hem runs in a slow wave.
nonisolated struct ClothShape: Shape {
    /// Depth of the rope under the cloth, from the top of the frame, at the left, middle and right.
    var left: CGFloat = 0
    var middle: CGFloat = 0
    /// -1...1, which way the wind pushes. 0 hangs still.
    var wind: CGFloat = 0

    var animatableData: AnimatablePair<CGFloat, AnimatablePair<CGFloat, CGFloat>> {
        get { .init(wind, .init(left, middle)) }
        set { wind = newValue.first; left = newValue.second.first; middle = newValue.second.second }
    }

    func path(in rect: CGRect) -> Path {
        let lean = wind * 7
        let hem = rect.maxY - 6
        let wave = 5 + wind * 4
        let topLeft = CGPoint(x: rect.minX, y: rect.minY + left + 5)
        let topRight = CGPoint(x: rect.maxX, y: rect.minY + left + 5)
        var path = Path()
        path.move(to: topLeft)
        path.addQuadCurve(to: topRight, control: CGPoint(x: rect.midX, y: rect.minY + middle * 2 - left + 1))
        path.addCurve(to: CGPoint(x: rect.maxX + lean - 1, y: hem - wind * 3),
                      control1: CGPoint(x: rect.maxX - 1, y: rect.minY + rect.height * 0.4),
                      control2: CGPoint(x: rect.maxX + lean * 0.3, y: rect.minY + rect.height * 0.7))
        let width = rect.width
        path.addCurve(to: CGPoint(x: rect.minX + width * 0.5 + lean, y: hem),
                      control1: CGPoint(x: rect.maxX - width * 0.17 + lean, y: hem + wave),
                      control2: CGPoint(x: rect.maxX - width * 0.33 + lean, y: hem - wave))
        path.addCurve(to: CGPoint(x: rect.minX + lean + 1, y: hem + wind * 2),
                      control1: CGPoint(x: rect.minX + width * 0.33 + lean, y: hem + wave),
                      control2: CGPoint(x: rect.minX + width * 0.17 + lean, y: hem - wave))
        path.addCurve(to: topLeft,
                      control1: CGPoint(x: rect.minX + lean * 0.3, y: rect.minY + rect.height * 0.7),
                      control2: CGPoint(x: rect.minX + 1, y: rect.minY + rect.height * 0.4))
        path.closeSubpath()
        return path
    }
}
