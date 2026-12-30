import SwiftUI

/// A row of cloud puffs: the edge a page rides in on.
nonisolated struct CloudCrest: Shape {
    var seed = 0

    func path(in rect: CGRect) -> Path {
        var path = Path(CGRect(x: rect.minX, y: rect.midY, width: rect.width, height: rect.height / 2))
        let radius = rect.height * 0.62
        let count = Int((rect.width / (radius * 0.95)).rounded(.up)) + 1
        for step in 0...count {
            let swell = radius * (0.76 + 0.24 * sin(Double(step * 2 + seed) * 1.7))
            let x = rect.minX + Double(step) * radius * 0.95 - radius * 0.3
            path.addEllipse(in: CGRect(x: x - swell, y: rect.midY - swell * 0.75, width: swell * 2, height: swell * 1.8))
        }
        return path
    }
}
