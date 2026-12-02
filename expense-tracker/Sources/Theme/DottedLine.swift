import SwiftUI

/// A horizontal line through the middle of its frame; stroked with a dash it becomes a leader or
/// the plan line on the runway.
struct DottedLine: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}
