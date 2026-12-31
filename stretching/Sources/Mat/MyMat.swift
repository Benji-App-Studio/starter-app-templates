import SwiftUI

/// Your own mat, from the first class to the last one. When it gets long, the oldest part is on a roll
/// at the left end. It only ever grows.
struct MyMat: View, Animatable {
    let history: MatHistory
    var height: CGFloat = 76
    var woven: Double = 1

    nonisolated var animatableData: Double {
        get { woven }
        set { woven = newValue }
    }

    var body: some View {
        ZStack(alignment: .leading) {
            // The warp: the plain threads a new mat starts with.
            Canvas { context, size in
                var warp = Path()
                for y in stride(from: 2.0, to: size.height, by: 4) {
                    warp.move(to: CGPoint(x: 0, y: y))
                    warp.addLine(to: CGPoint(x: size.width, y: y))
                }
                context.stroke(warp, with: .color(Theme.muted.opacity(0.28)), lineWidth: 1)
            }
            WovenMat(stripes: history.stripes, woven: woven)
                .padding(.leading, history.rolledUp.isEmpty ? 0 : 14)
            if let edge = history.rolledUp.last {
                MatRoll(color: edge.color, thickness: min(34, 18 + CGFloat(history.rolledUp.count) / 6))
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}
