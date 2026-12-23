import SwiftUI

/// A gentle wave across its frame, drawn as a dotted line behind the welcome art.
struct DottedWave: Shape {
    var phase: Double = 0
    var waves: Double = 1.5

    nonisolated func path(in rect: CGRect) -> Path {
        Path { path in
            let steps = 60
            for step in 0...steps {
                let progress = Double(step) / Double(steps)
                let x = rect.minX + rect.width * progress
                let y = rect.midY + sin((progress * waves + phase) * 2 * .pi) * rect.height / 2
                if step == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
        }
    }
}
