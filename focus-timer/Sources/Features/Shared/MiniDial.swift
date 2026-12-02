import SwiftUI

/// A small dial glyph: a wedge for a number of minutes. It leads each saved session and each
/// length option, so a length always reads as a turn of the dial.
struct MiniDial: View {
    let minutes: Int
    var tint = Theme.secondary
    var size = Theme.Size.miniDial

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.hairline, lineWidth: Theme.Dial.faceStroke)
            DialWedge(degrees: Double(min(minutes, Theme.Dial.maxMinutes)) / Double(Theme.Dial.maxMinutes) * 360)
                .fill(tint)
                .padding(size * Theme.Dial.miniInset)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
