import SwiftUI

/// The tumbler's outline and its water, worked out for one drawing size. A slightly tapered glass
/// with rounded corners at the base; the water fills from the base up to `level`.
struct GlassGeometry {
    let size: CGSize

    private var width: CGFloat { size.width }
    private var height: CGFloat { size.height }
    private var rimY: CGFloat { height * Theme.GlassShape.rimY }
    private var baseY: CGFloat { height * Theme.GlassShape.baseY }
    private var left: CGFloat { width * Theme.GlassShape.rimLeft }
    private var right: CGFloat { width * Theme.GlassShape.rimRight }
    private var baseLeft: CGFloat { width * Theme.GlassShape.baseLeft }
    private var baseRight: CGFloat { width * Theme.GlassShape.baseRight }
    private var corner: CGFloat { width * Theme.GlassShape.corner }
    private var wall: CGFloat { width * Theme.GlassShape.wall }

    /// Where the surface sits when the glass is full, and where it sits when empty.
    private var fullY: CGFloat { rimY + wall * Theme.GlassShape.fullBelowRim }
    private var emptyY: CGFloat { baseY - wall }

    var edgeWidth: CGFloat { max(Theme.GlassShape.minLine, width * Theme.GlassShape.edgeWidth) }

    var outline: Path {
        var path = Path()
        path.move(to: CGPoint(x: left, y: rimY))
        path.addLine(to: CGPoint(x: right, y: rimY))
        path.addLine(to: CGPoint(x: baseRight + corner * Theme.GlassShape.cornerFlare, y: baseY - corner))
        path.addQuadCurve(to: CGPoint(x: baseRight - corner, y: baseY), control: CGPoint(x: baseRight, y: baseY))
        path.addLine(to: CGPoint(x: baseLeft + corner, y: baseY))
        path.addQuadCurve(to: CGPoint(x: baseLeft - corner * Theme.GlassShape.cornerFlare, y: baseY - corner), control: CGPoint(x: baseLeft, y: baseY))
        path.closeSubpath()
        return path
    }

    /// The soft shadow under the base, where the glass meets the sill.
    var sill: Path {
        let spread = width * Theme.GlassShape.sillSpread
        let sillHeight = height * Theme.GlassShape.sillHeight
        return Path(ellipseIn: CGRect(
            x: baseLeft - spread,
            y: baseY - sillHeight / 2,
            width: baseRight - baseLeft + spread * 2,
            height: sillHeight
        ))
    }

    /// The band of light running down the left wall.
    var highlight: Path {
        let inset = width * Theme.GlassShape.highlightInset
        var path = Path()
        let top = Theme.GlassShape.highlightTop
        path.move(to: CGPoint(x: left + inset * top.across, y: rimY + inset * top.down))
        path.addLine(to: CGPoint(
            x: baseLeft + inset * Theme.GlassShape.highlightBottomAcross,
            y: baseY - corner * Theme.GlassShape.highlightBottomCorner
        ))
        return path
    }

    var highlightWidth: CGFloat { width * Theme.GlassShape.highlightWidth }

    func surfaceY(level: Double) -> CGFloat {
        fullY + (1 - min(1, max(0, level))) * (emptyY - fullY)
    }

    /// A body of water with a sine surface at `surfaceY`, closed down past the base.
    func water(surfaceY: CGFloat, amplitude: CGFloat, phase: Double) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: height))
        path.addLine(to: CGPoint(x: 0, y: surfaceY))
        let segments = Theme.Wave.segments
        for index in 0...segments {
            let x = width / CGFloat(segments) * CGFloat(index)
            let angle = Double(x / width) * 2 * .pi * Theme.Wave.frequency + phase
            path.addLine(to: CGPoint(x: x, y: surfaceY + CGFloat(sin(angle)) * amplitude))
        }
        path.addLine(to: CGPoint(x: width, y: height))
        path.closeSubpath()
        return path
    }

    /// Quarter marks just inside the right wall; the half mark is longer.
    var marks: [Path] {
        [0.25, 0.5, 0.75].map { level in
            let y = surfaceY(level: level)
            let wallX = right - (y - rimY) / (baseY - rimY) * (right - baseRight) - wall * Theme.GlassShape.markInset
            let length = width * (level == 0.5 ? Theme.GlassShape.markLong : Theme.GlassShape.markShort)
            var path = Path()
            path.move(to: CGPoint(x: wallX - length, y: y))
            path.addLine(to: CGPoint(x: wallX, y: y))
            return path
        }
    }

    var markWidth: CGFloat { max(Theme.GlassShape.minLine, width * Theme.GlassShape.markWidth) }
}
