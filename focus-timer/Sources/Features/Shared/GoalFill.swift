import SwiftUI

/// The filled part of a goal bar: a capsule from the leading edge across `fraction` of the width.
@Animatable
nonisolated struct GoalFill: Shape {
    var fraction: Double

    nonisolated func path(in rect: CGRect) -> Path {
        let width = rect.width * min(max(fraction, 0), 1)
        guard width > 0 else { return Path() }
        // Never narrower than the bar is tall, so a small share still reads as a round end.
        let filled = CGRect(x: rect.minX, y: rect.minY, width: max(width, rect.height), height: rect.height)
        return Path(roundedRect: filled, cornerRadius: rect.height / 2)
    }
}
