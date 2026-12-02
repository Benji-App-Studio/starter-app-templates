import SwiftUI

/// The glass drawn once, with a calm surface and no timeline: for empty states and small marks,
/// so only the hero glass keeps the ambient loop.
struct StillGlass: View {
    let level: Double

    var body: some View {
        GlassDrawing(level: level, time: 0, swell: 0, showsMarks: false)
            .aspectRatio(1 / Theme.GlassShape.aspect, contentMode: .fit)
            .accessibilityHidden(true)
    }
}
