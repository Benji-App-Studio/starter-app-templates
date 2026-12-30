import SwiftUI

/// The mood's colour behind Pip's face. A new colour spreads from the face over the old one, like
/// paint in water, instead of being switched.
struct MoodWash: View {
    let color: Color
    let top: Double
    let bottom: Double

    var body: some View {
        ZStack {
            // Opaque, so the old colour does not show through the new one.
            Theme.card
                .overlay {
                    LinearGradient(colors: [color.opacity(top), color.opacity(bottom)], startPoint: .top, endPoint: .bottom)
                }
                .id(color)
                .transition(SpreadTransition(origin: UnitPoint(x: 0.5, y: 0.4)))
        }
        .animation(Motion.fill, value: color)
    }
}
