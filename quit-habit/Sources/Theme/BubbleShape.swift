import SwiftUI

/// A rounded speech bubble with a small tail on one edge, pointing at whoever is talking.
nonisolated struct BubbleShape: Shape {
    enum Tail {
        case none, leading, trailing, bottom
    }

    var tail = Tail.leading
    /// Matches `Theme.Radius.bubble` and `Theme.Size.bubbleTail`; a Shape draws off the main actor.
    var radius: CGFloat = 16
    var tailSize: CGFloat = 10
    /// Where along the edge the tail sits, 0…1 (top to bottom on a side, left to right below).
    var position: CGFloat = 0.5

    func path(in rect: CGRect) -> Path {
        let bubble = Path(roundedRect: rect, cornerRadius: radius, style: .continuous)
        guard tail != .none else { return bubble }
        let y = min(max(rect.minY + radius + tailSize, rect.minY + rect.height * position), rect.maxY - radius - tailSize)
        let x = min(max(rect.minX + radius + tailSize, rect.minX + rect.width * position), rect.maxX - radius - tailSize)
        var point = Path()
        switch tail {
        case .none, .leading:
            point.addLines([CGPoint(x: rect.minX + 1, y: y - tailSize), CGPoint(x: rect.minX - tailSize, y: y), CGPoint(x: rect.minX + 1, y: y + tailSize)])
        case .trailing:
            point.addLines([CGPoint(x: rect.maxX - 1, y: y - tailSize), CGPoint(x: rect.maxX + tailSize, y: y), CGPoint(x: rect.maxX - 1, y: y + tailSize)])
        case .bottom:
            point.addLines([CGPoint(x: x - tailSize, y: rect.maxY - 1), CGPoint(x: x, y: rect.maxY + tailSize), CGPoint(x: x + tailSize, y: rect.maxY - 1)])
        }
        point.closeSubpath()
        return bubble.union(point)
    }
}
