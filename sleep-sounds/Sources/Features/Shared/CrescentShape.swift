import SwiftUI

/// A crescent moon: one circle with a second, offset circle cut out of it.
nonisolated struct CrescentShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        let size = min(rect.width, rect.height)
        let outer = CGRect(x: rect.midX - size / 2, y: rect.midY - size / 2, width: size, height: size)
        let inner = outer.offsetBy(dx: size * 0.3, dy: -size * 0.18)
        return Path(ellipseIn: outer).subtracting(Path(ellipseIn: inner))
    }
}
