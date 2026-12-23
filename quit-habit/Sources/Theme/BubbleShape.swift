import SwiftUI

/// A rounded speech bubble with a small tail on one edge, pointing at whoever is talking.
nonisolated struct BubbleShape: Shape {
    /// The tail points down from the bottom edge (chat pages, where the speaker stands below) instead
    /// of left from the leading edge (quiz pages, where Nimbus sits beside the bubble).
    var tailOnBottom = false
    /// Matches `Theme.Radius.bubble` and `Theme.Size.bubbleTail`; a Shape draws off the main actor.
    var radius: CGFloat = 16
    var tailSize: CGFloat = 10
    /// Where along the edge the tail sits, 0…1 (top to bottom on the leading edge, left to right below).
    var position: CGFloat = 0.5

    func path(in rect: CGRect) -> Path {
        var path = Path(roundedRect: rect, cornerRadius: radius, style: .continuous)
        if !tailOnBottom {
            let y = min(max(rect.minY + radius + tailSize, rect.minY + rect.height * position), rect.maxY - radius - tailSize)
            path.move(to: CGPoint(x: rect.minX, y: y - tailSize))
            path.addLine(to: CGPoint(x: rect.minX - tailSize, y: y))
            path.addLine(to: CGPoint(x: rect.minX, y: y + tailSize))
        } else {
            let x = min(max(rect.minX + radius + tailSize, rect.minX + rect.width * position), rect.maxX - radius - tailSize)
            path.move(to: CGPoint(x: x - tailSize, y: rect.maxY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY + tailSize))
            path.addLine(to: CGPoint(x: x + tailSize, y: rect.maxY))
        }
        path.closeSubpath()
        return path
    }
}
