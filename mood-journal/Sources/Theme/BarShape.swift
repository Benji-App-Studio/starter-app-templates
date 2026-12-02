import SwiftUI

/// A rounded bar filled to `fraction` of its width. Animatable, so a new value fills smoothly.
@Animatable
nonisolated struct BarShape: Shape {
    var fraction: Double

    nonisolated func path(in rect: CGRect) -> Path {
        let width = max(rect.height, rect.width * min(1, max(0, fraction)))
        return Path(roundedRect: CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height), cornerRadius: rect.height / 2)
    }
}
