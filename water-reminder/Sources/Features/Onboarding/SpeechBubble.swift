import SwiftUI

/// A rounded card with a small tail at the bottom centre, like a speech bubble.
nonisolated struct SpeechBubble: Shape {
    var radius: CGFloat
    var tail: CGSize

    func path(in rect: CGRect) -> Path {
        let body = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height - tail.height)
        var path = Path(roundedRect: body, cornerRadius: radius, style: .continuous)
        var tip = Path()
        tip.move(to: CGPoint(x: rect.midX - tail.width / 2, y: body.maxY - 1))
        tip.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        tip.addLine(to: CGPoint(x: rect.midX + tail.width / 2, y: body.maxY - 1))
        tip.closeSubpath()
        path.addPath(tip)
        return path
    }
}
