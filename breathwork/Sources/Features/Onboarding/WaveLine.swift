import SwiftUI

/// One slow sine wave across the welcome screen, drawn in once.
nonisolated struct WaveLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let steps = 120
        for i in 0...steps {
            let x = rect.width * CGFloat(i) / CGFloat(steps)
            let y = rect.midY + sin(Double(i) / Double(steps) * .pi * 2.4 + 0.5) * rect.height * 0.38
            i == 0 ? path.move(to: CGPoint(x: x, y: y)) : path.addLine(to: CGPoint(x: x, y: y))
        }
        return path
    }
}
