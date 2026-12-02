import SwiftUI

/// The grip at the end of the wedge, where a finger would turn a real timer.
struct DialKnob: View {
    let tint: Color
    let diameter: CGFloat
    let strokeWidth: CGFloat

    var body: some View {
        Circle()
            .fill(Theme.raised)
            .stroke(tint, lineWidth: strokeWidth)
            .frame(width: diameter, height: diameter)
    }
}
