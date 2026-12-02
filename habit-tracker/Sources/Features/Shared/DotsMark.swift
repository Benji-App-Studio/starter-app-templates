import SwiftUI

/// The brand mark: three by three dots. Filled ones are the accent, the next one is a ring, the rest
/// are empty sockets. Used by the empty states.
struct DotsMark: View {
    var filled = 0
    var size: CGFloat = Theme.Size.emptyMark

    /// Dot radius as a share of one cell.
    private static let dotRatio = 0.3
    private static let ringWidth: CGFloat = 4

    var body: some View {
        Canvas { context, canvasSize in
            let step = canvasSize.width / 3
            let radius = step * Self.dotRatio
            for index in 0..<9 {
                let center = CGPoint(x: step * (Double(index % 3) + 0.5), y: step * (Double(index / 3) + 0.5))
                let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                if index < filled {
                    context.fill(Path(ellipseIn: rect), with: .color(Theme.accent))
                } else if index == filled {
                    let ring = Self.ringWidth
                    context.stroke(Path(ellipseIn: rect.insetBy(dx: ring / 2, dy: ring / 2)), with: .color(Theme.accent), lineWidth: ring)
                } else {
                    context.fill(Path(ellipseIn: rect), with: .color(Theme.track))
                }
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
