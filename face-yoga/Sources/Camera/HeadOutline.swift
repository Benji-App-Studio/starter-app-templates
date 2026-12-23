import SwiftUI

/// A head-and-shoulders outline to line the face up with.
nonisolated struct HeadOutline: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let head = CGRect(x: rect.minX + width * 0.25, y: rect.minY + height * 0.08, width: width * 0.5, height: height * 0.56)
        path.addEllipse(in: head)
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addCurve(to: CGPoint(x: rect.minX + width * 0.38, y: rect.minY + height * 0.72),
                      control1: CGPoint(x: rect.minX + width * 0.02, y: rect.minY + height * 0.8),
                      control2: CGPoint(x: rect.minX + width * 0.36, y: rect.minY + height * 0.84))
        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addCurve(to: CGPoint(x: rect.minX + width * 0.62, y: rect.minY + height * 0.72),
                      control1: CGPoint(x: rect.minX + width * 0.98, y: rect.minY + height * 0.8),
                      control2: CGPoint(x: rect.minX + width * 0.64, y: rect.minY + height * 0.84))
        return path
    }
}
