import SwiftUI

/// Draws what stands on the table, as it looks by day: the plate, the dish, the candle with its hours, the pot of wax.
struct CandlePainter {
    let frame: CandleFrame
    let layout: TableLayout
    private let place: CandlePlace

    init(frame: CandleFrame, layout: TableLayout) {
        self.frame = frame
        self.layout = layout
        place = CandlePlace(frame, layout)
    }

    func paintThings(_ context: inout GraphicsContext, size: CGSize) {
        if frame.plate > 0.001 { paintPlate(context) }
        if frame.pot < 0.999 { paintDish(context) }
        if frame.pot > 0.001 {
            paintPotInside(context)
            var above = context
            // Under the edge of the pot nothing of the candle is seen.
            above.clip(to: Path(CGRect(x: 0, y: -400, width: size.width, height: potTop + 400 + 6)))
            paintCandle(above)
            paintPotFront(context)
        } else {
            paintCandle(context)
            paintCutPiece(context)
        }
    }

    // MARK: The candle

    private func paintCandle(_ context: GraphicsContext) {
        let width = place.width, x = place.x, top = place.top, base = place.base
        let height = base - top
        let isGone = height < 3
        if !isGone {
            let body = waxShape(x: x, top: top, base: base, width: width)
            context.fill(body, with: .linearGradient(
                Gradient(stops: [.init(color: Color(hex: 0xE59A2B), location: 0), .init(color: Color(hex: 0xFFCF74), location: 0.26),
                                 .init(color: Color(hex: 0xFBBB48), location: 0.55), .init(color: Color(hex: 0xC97D1C), location: 1)]),
                startPoint: CGPoint(x: x - width / 2, y: 0), endPoint: CGPoint(x: x + width / 2, y: 0)))
            if frame.thickness > 0.5 { paintHours(context, width: width) }
            if frame.pot < 0.5 { paintDrips(context, width: width, height: height) }
            paintTop(context, width: width)
        }
        // The wick.
        var wick = Path()
        let foot = isGone ? CGPoint(x: x, y: base + 1) : CGPoint(x: x, y: top + 2)
        wick.move(to: foot)
        wick.addQuadCurve(to: CGPoint(x: x + 1.5, y: foot.y - 13), control: CGPoint(x: x - 1.5, y: foot.y - 7))
        context.stroke(wick, with: .color(Color(hex: frame.isLit ? 0x2B1B18 : 0xF3E6CF)), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
    }

    /// A cylinder seen a little from above.
    private func waxShape(x: CGFloat, top: CGFloat, base: CGFloat, width: CGFloat) -> Path {
        let half = width / 2, sag = width * 0.13
        var path = Path()
        path.move(to: CGPoint(x: x - half, y: top))
        path.addLine(to: CGPoint(x: x - half, y: base - sag * 0.6))
        path.addQuadCurve(to: CGPoint(x: x + half, y: base - sag * 0.6), control: CGPoint(x: x, y: base + sag * 1.5))
        path.addLine(to: CGPoint(x: x + half, y: top))
        path.addQuadCurve(to: CGPoint(x: x - half, y: top), control: CGPoint(x: x, y: top - sag * 1.6))
        path.closeSubpath()
        return path
    }

    /// The melted pool on top.
    private func paintTop(_ context: GraphicsContext, width: CGFloat) {
        let sag = width * 0.13
        let rim = CGRect(x: place.x - width / 2, y: place.top - sag, width: width, height: sag * 2)
        context.fill(Path(ellipseIn: rim), with: .color(Color(hex: 0xFFD98A)))
        guard width > 24 else { return }
        let pool = rim.insetBy(dx: width * 0.12, dy: sag * 0.34)
        context.fill(Path(ellipseIn: pool), with: .linearGradient(
            Gradient(colors: [Color(hex: 0xD98E22), Color(hex: 0xF7B94C)]), startPoint: CGPoint(x: 0, y: pool.minY), endPoint: CGPoint(x: 0, y: pool.maxY)))
    }

    /// One line for each hour, pressed into the wax.
    private func paintHours(_ context: GraphicsContext, width: CGFloat) {
        let half = width / 2, sag = width * 0.13
        let whole = Int(frame.hours.rounded(.up))
        for hour in 1..<max(2, whole) where Double(hour) < frame.left - 0.15 {
            // Counted from the top, so the lines come one after another.
            let order = frame.hours - Double(hour)
            let strength = min(1, max(0, frame.pressed - order))
            guard strength > 0 else { continue }
            let y = place.base - CGFloat(hour) * place.hour
            var line = Path()
            line.move(to: CGPoint(x: place.x - half, y: y))
            line.addQuadCurve(to: CGPoint(x: place.x + half, y: y), control: CGPoint(x: place.x, y: y + sag * 1.9))
            context.stroke(line, with: .color(Color(hex: 0x9A5A10).opacity(0.5 * strength)), lineWidth: 1.6)
            context.stroke(line.offsetBy(dx: 0, dy: 1.7), with: .color(Color(hex: 0xFFE7B0).opacity(0.75 * strength)), lineWidth: 1)
        }
    }

    /// Wax that ran over the edge. It gets longer while the candle burns.
    private func paintDrips(_ context: GraphicsContext, width: CGFloat, height: CGFloat) {
        let burned = frame.hours - frame.left
        guard frame.isLit, burned > 0.05 else { return }
        let drips: [(place: CGFloat, length: CGFloat, size: CGFloat, start: Double)] = [
            (-0.40, 46, 8, 0), (0.20, 30, 7, 0.6), (0.43, 62, 7.5, 1.8), (-0.12, 20, 6, 3.5),
        ]
        for drip in drips {
            let grown = min(1, max(0, burned - drip.start) / 3.2)
            guard grown > 0 else { continue }
            let length = min(drip.length * grown + 5, height - 6)
            guard length > 6 else { continue }
            let x = place.x + drip.place * width
            let rect = CGRect(x: x - drip.size / 2, y: place.top - 1, width: drip.size, height: length)
            context.fill(Path(roundedRect: rect, cornerRadius: drip.size / 2), with: .linearGradient(
                Gradient(colors: [Color(hex: 0xFFDB90), Color(hex: 0xEFA737)]), startPoint: CGPoint(x: rect.minX, y: 0), endPoint: CGPoint(x: rect.maxX, y: 0)))
            let drop = CGRect(x: x - drip.size * 0.66, y: rect.maxY - drip.size * 1.1, width: drip.size * 1.32, height: drip.size * 1.45)
            context.fill(Path(ellipseIn: drop), with: .color(Color(hex: 0xF7B548)))
            context.fill(Path(ellipseIn: CGRect(x: drop.minX + 2, y: drop.minY + 3, width: 2.4, height: 3.6)), with: .color(.white.opacity(0.8)))
        }
    }

    /// The piece that was cut off tips over and falls behind the table.
    private func paintCutPiece(_ context: GraphicsContext) {
        guard let cut = frame.cut else { return }
        let t = cut.age / 0.9
        let length = cut.hours * place.hour
        var piece = context
        piece.opacity = 1 - max(0, t - 0.7) / 0.3
        piece.translateBy(x: place.x + 120 * t, y: place.top - 2 - 26 * sin(t * .pi * 0.6) + 420 * t * t)
        piece.rotate(by: .degrees(118 * t))
        let shape = waxShape(x: 0, top: -length, base: 0, width: place.width)
        piece.fill(shape, with: .linearGradient(Gradient(colors: [Color(hex: 0xE59A2B), Color(hex: 0xFFCF74), Color(hex: 0xC97D1C)]),
                                                startPoint: CGPoint(x: -place.width / 2, y: 0), endPoint: CGPoint(x: place.width / 2, y: 0)))
    }

    // MARK: The dish

    private func paintDish(_ context: GraphicsContext) {
        var context = context
        context.opacity = 1 - frame.pot
        let y = layout.base(frame.panel), x = place.x
        let scale = 1 - 0.22 * frame.panel
        let width = layout.candleWidth * 2.25 * scale, height = width * 0.27
        var shadow = context
        shadow.addFilter(.blur(radius: 7))
        shadow.fill(Path(ellipseIn: CGRect(x: x - width * 0.5, y: y - height * 0.1, width: width * 1.12, height: height * 1.1)), with: .color(Color(hex: 0x1C3050).opacity(0.34)))
        // The handle.
        let ring = CGRect(x: x + width * 0.42, y: y - height * 0.62, width: width * 0.25, height: width * 0.22)
        context.stroke(Path(ellipseIn: ring), with: .color(Color(hex: 0xC9D6E6)), lineWidth: 7 * scale)
        context.stroke(Path(ellipseIn: ring.offsetBy(dx: -0.5, dy: -1)), with: .color(.white), lineWidth: 4.5 * scale)
        let outer = CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height)
        context.fill(Path(ellipseIn: outer.offsetBy(dx: 0, dy: 5 * scale)), with: .color(Color(hex: 0xB7C7DB)))
        context.fill(Path(ellipseIn: outer), with: .color(.white))
        context.stroke(Path(ellipseIn: outer.insetBy(dx: 1.5, dy: 1)), with: .color(Color(hex: 0x2F5FA8)), lineWidth: 2.6)
        let well = outer.insetBy(dx: width * 0.11, dy: height * 0.15)
        context.fill(Path(ellipseIn: well), with: .linearGradient(Gradient(colors: [Color(hex: 0xCBD8E8), Color(hex: 0xF2F6FB)]),
                                                                  startPoint: CGPoint(x: 0, y: well.minY), endPoint: CGPoint(x: 0, y: well.maxY)))
        // Burned wax lies in the dish.
        let burned = frame.isLit ? min(1, (frame.hours - frame.left) / max(1, frame.hours)) : 0
        if burned > 0.02 || frame.left < 0.05 {
            let spread = width * (0.27 + 0.13 * burned)
            context.fill(Path(ellipseIn: CGRect(x: x - spread, y: y - height * 0.34, width: spread * 2, height: height * 0.72)), with: .radialGradient(
                Gradient(colors: [Color(hex: 0xFFD27A), Color(hex: 0xEDA435)]), center: CGPoint(x: x, y: y), startRadius: 2, endRadius: spread))
        }
    }

    // MARK: The plate

    private func paintPlate(_ context: GraphicsContext) {
        var context = context
        let y = layout.base(frame.panel) + 20 + (1 - frame.plate) * 220
        let x = layout.size.width * 0.755, width = min(176, layout.size.width * 0.39), height = width * 0.27
        var shadow = context
        shadow.addFilter(.blur(radius: 8))
        shadow.fill(Path(ellipseIn: CGRect(x: x - width * 0.5, y: y - height * 0.18, width: width * 1.06, height: height * 1.15)), with: .color(Color(hex: 0x1C3050).opacity(0.3)))
        let outer = CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height)
        context.fill(Path(ellipseIn: outer.offsetBy(dx: 0, dy: 5)), with: .color(Color(hex: 0xBDCBDD)))
        context.fill(Path(ellipseIn: outer), with: .color(.white))
        context.stroke(Path(ellipseIn: outer.insetBy(dx: 7, dy: 2.6)), with: .color(Color(hex: 0x6FA6CF)), lineWidth: 2.4)
        let well = outer.insetBy(dx: width * 0.16, dy: height * 0.2)
        context.fill(Path(ellipseIn: well), with: .linearGradient(Gradient(colors: [Color(hex: 0xD3DEEB), Color(hex: 0xF7FAFD)]),
                                                                  startPoint: CGPoint(x: 0, y: well.minY), endPoint: CGPoint(x: 0, y: well.maxY)))
        guard frame.lid > 0.002 else { return }
        // The lid lifts off and goes up out of the picture.
        let lift = 1 - frame.lid
        context.translateBy(x: x + lift * 60, y: y - height * 0.06 - lift * lift * 620)
        context.rotate(by: .degrees(lift * 16))
        let dome = CGRect(x: -width * 0.41, y: -width * 0.40, width: width * 0.82, height: width * 0.80)
        var half = Path()
        half.addArc(center: CGPoint(x: dome.midX, y: 0), radius: dome.width / 2, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        half.addQuadCurve(to: CGPoint(x: dome.minX, y: 0), control: CGPoint(x: dome.midX, y: height * 0.62))
        half.closeSubpath()
        context.fill(half, with: .linearGradient(
            Gradient(stops: [.init(color: Color(hex: 0x93A6BE), location: 0), .init(color: Color(hex: 0xF7FAFD), location: 0.3),
                             .init(color: Color(hex: 0xC6D3E2), location: 0.62), .init(color: Color(hex: 0x7F93AE), location: 1)]),
            startPoint: CGPoint(x: dome.minX, y: 0), endPoint: CGPoint(x: dome.maxX, y: 0)))
        context.fill(Path(ellipseIn: CGRect(x: -7, y: dome.minY - 12, width: 14, height: 14)), with: .color(Color(hex: 0xDDE6F0)))
    }

    // MARK: The pot of wax

    private var potWidth: CGFloat { layout.candleWidth * 2.3 }
    private var potTop: CGFloat { layout.base(1) - 48 + (1 - frame.pot) * 320 }

    private func paintPotInside(_ context: GraphicsContext) {
        let x = layout.candleX, width = potWidth, lip = width * 0.15
        context.fill(Path(ellipseIn: CGRect(x: x - width / 2, y: potTop - lip, width: width, height: lip * 2)), with: .color(Color(hex: 0x8C4A2C)))
        // The wax moves when something goes into it.
        let wave = sin(frame.time * 9) * 1.6 * frame.dip
        context.fill(Path(ellipseIn: CGRect(x: x - width * 0.44, y: potTop - lip * 0.62 + wave, width: width * 0.88, height: lip * 1.5)), with: .linearGradient(
            Gradient(colors: [Color(hex: 0xE49A2C), Color(hex: 0xFFC65F)]), startPoint: CGPoint(x: 0, y: potTop - lip), endPoint: CGPoint(x: 0, y: potTop + lip)))
    }

    private func paintPotFront(_ context: GraphicsContext) {
        let x = layout.candleX, width = potWidth, lip = width * 0.15, height: CGFloat = 58
        var shadow = context
        shadow.addFilter(.blur(radius: 7))
        shadow.fill(Path(ellipseIn: CGRect(x: x - width * 0.48, y: potTop + height - 6, width: width * 1.06, height: 22)), with: .color(Color(hex: 0x1C3050).opacity(0.35)))
        var front = Path()
        front.move(to: CGPoint(x: x - width / 2, y: potTop))
        front.addQuadCurve(to: CGPoint(x: x + width / 2, y: potTop), control: CGPoint(x: x, y: potTop + lip * 2))
        front.addLine(to: CGPoint(x: x + width * 0.45, y: potTop + height - 8))
        front.addQuadCurve(to: CGPoint(x: x - width * 0.45, y: potTop + height - 8), control: CGPoint(x: x, y: potTop + height + lip * 1.5))
        front.closeSubpath()
        context.fill(front, with: .linearGradient(
            Gradient(stops: [.init(color: Color(hex: 0xA65433), location: 0), .init(color: Color(hex: 0xF0A37A), location: 0.28),
                             .init(color: Color(hex: 0xCB7048), location: 0.6), .init(color: Color(hex: 0x87402A), location: 1)]),
            startPoint: CGPoint(x: x - width / 2, y: 0), endPoint: CGPoint(x: x + width / 2, y: 0)))
        var edge = Path()
        edge.move(to: CGPoint(x: x - width / 2, y: potTop))
        edge.addQuadCurve(to: CGPoint(x: x + width / 2, y: potTop), control: CGPoint(x: x, y: potTop + lip * 2))
        context.stroke(edge, with: .color(Color(hex: 0xFFD0B0)), lineWidth: 3)
    }
}
