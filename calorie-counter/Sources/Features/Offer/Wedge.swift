import SwiftUI

/// A pie slice centred on `center` degrees (0 is the top, clockwise), `width` degrees wide.
struct Wedge: Shape {
    let center: Double
    let width: Double

    nonisolated func path(in rect: CGRect) -> Path {
        let mid = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        return Path { path in
            path.move(to: mid)
            path.addArc(center: mid, radius: radius,
                        startAngle: .degrees(center - width / 2 - 90), endAngle: .degrees(center + width / 2 - 90), clockwise: false)
            path.closeSubpath()
        }
    }
}
