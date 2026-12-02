import SwiftUI

/// One ring: a flat track and a printed arc trimmed to `progress`, starting at twelve o'clock.
/// Butt caps, like ink on a label; an empty arc draws nothing.
struct RingArc: View {
    let diameter: CGFloat
    let lineWidth: CGFloat
    /// 0...1.
    let progress: Double
    let color: Color
    let track: Color

    var body: some View {
        ZStack {
            Circle()
                .stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: diameter, height: diameter)
    }
}
