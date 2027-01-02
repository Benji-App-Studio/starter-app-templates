import SwiftUI

/// Which side the rope comes in on. It runs to the other side and turns there.
enum RopeSide {
    case leading, trailing
}

/// One row of the line: the rope from side to side over its wheels and whatever hangs on it.
struct LineStretch<Content: View>: View {
    let side: RopeSide
    let sag: CGFloat
    /// Where "now" is on this stretch, 0...1 along the way the rope runs.
    var now: Double?
    var travel: CGFloat = 0
    @ViewBuilder let content: Content

    private var ropeY: CGFloat { (now == nil ? 0 : Theme.Size.walker) + 16 }

    var body: some View {
        content
            .padding(.top, ropeY)
            .padding(.horizontal, Theme.Size.ropeInset)
            .frame(maxWidth: .infinity)
            .background { RopeRow(side: side, ropeY: ropeY, sag: sag, travel: travel) }
            .overlay(alignment: .topLeading) {
                if let now {
                    GeometryReader { proxy in
                        let curve = RopeRow.curve(width: proxy.size.width, y: ropeY, sag: sag)
                        let part = side == .leading ? now : 1 - now
                        let x = curve.from + 24 + (curve.to - curve.from - 48) * part
                        Walker(facesLeading: side == .trailing)
                            .position(x: x, y: curve.height(at: x) - Theme.Size.walker / 2 + 3)
                    }
                    .allowsHitTesting(false)
                }
            }
    }
}

/// The rope of one row, drawn again on each frame while it sags or runs.
struct RopeRow: View, Animatable {
    let side: RopeSide
    let ropeY: CGFloat
    var sag: CGFloat
    var travel: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { .init(sag, travel) }
        set { sag = newValue.first; travel = newValue.second }
    }

    static func curve(width: CGFloat, y: CGFloat, sag: CGFloat) -> RopeCurve {
        let edge = Theme.Spacing.gutter + Theme.Size.pulley
        return RopeCurve(from: edge, to: width - edge, y: y, sag: sag)
    }

    var body: some View {
        Canvas { context, size in
            let curve = Self.curve(width: size.width, y: ropeY, sag: sag)
            let radius = Theme.Size.pulley
            let enters = side == .leading ? curve.from : curve.to
            let leaves = side == .leading ? curve.to : curve.from
            // The rope hangs down on the outer side of a wheel.
            let out: CGFloat = side == .leading ? radius - 2 : 2 - radius
            var into = Path()
            into.move(to: CGPoint(x: enters - out, y: -1))
            into.addLine(to: CGPoint(x: enters - out, y: curve.y))
            context.rope(into, travel: travel)
            var away = Path()
            away.move(to: CGPoint(x: leaves + out, y: curve.y))
            away.addLine(to: CGPoint(x: leaves + out, y: size.height + 1))
            context.rope(away, travel: travel)
            context.rope(curve.path(reversed: side == .trailing), travel: travel)
            let turn = Angle(radians: travel / radius)
            context.pulley(at: CGPoint(x: enters, y: curve.y), turn: turn)
            context.pulley(at: CGPoint(x: leaves, y: curve.y), turn: turn)
        }
        .accessibilityHidden(true)
    }
}
