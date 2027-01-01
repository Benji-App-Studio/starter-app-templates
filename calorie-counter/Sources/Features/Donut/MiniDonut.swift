import SwiftUI

/// A small donut that shows a share as a bite: a day of the week, or how much of the day one food takes.
struct MiniDonut: View {
    let eaten: Double
    var size: CGFloat = 34

    var body: some View {
        DonutView(look: DonutLook(eaten: min(max(eaten, 0), 1)), detail: false)
            .frame(width: size * 0.84, height: size * 0.84)
            .frame(width: size, height: size)
            .background(Theme.plate, in: .circle)
            .overlay(Circle().strokeBorder(Theme.line.opacity(0.22), lineWidth: 1))
            .accessibilityHidden(true)
    }
}
