import SwiftUI

/// One frame of the water, from back to front: the far edge of the surface, the water, the stream, who floats, and a
/// thin layer of water in front, so legs and the foot of the ring are seen through it.
struct WaterPainter {
    let water: WaterBody
    let colors: WaterColors
    let size: CGSize

    func paint(_ context: inout GraphicsContext) {
        context.fill(body(offset: -7), with: .color(colors.back))
        context.fill(body(offset: 0), with: depth(opacity: 1))
        paintLight(context)
        for pour in water.pours { paint(pour, context) }
        if water.bottleX > -0.1, water.showsFriend { paintBottle(context) }
        if let friend = water.friend, water.showsFriend { paint(friend, context) }
        context.fill(body(offset: 6), with: depth(opacity: 0.5))
        paintClouds(context)
        context.stroke(line(offset: 6), with: .color(colors.line), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        for bubble in water.bubbles {
            let box = CGRect(x: bubble.x - bubble.radius, y: bubble.y - bubble.radius, width: bubble.radius * 2, height: bubble.radius * 2)
            context.stroke(Path(ellipseIn: box), with: .color(.white.opacity(0.55)), lineWidth: 1.2)
        }
        for drop in water.drops {
            let box = CGRect(x: drop.x - drop.radius, y: drop.y - drop.radius, width: drop.radius * 2, height: drop.radius * 2)
            context.fill(Path(ellipseIn: box), with: .color(tint(drop.color)))
        }
    }

    // MARK: Water

    private func line(offset: CGFloat) -> Path {
        var path = Path()
        let steps = 48
        for i in 0...steps {
            let x = CGFloat(i) / CGFloat(steps)
            let point = CGPoint(x: x * size.width, y: water.surfaceY(at: x) + offset)
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        return path
    }

    /// Everything under the surface.
    func body(offset: CGFloat) -> Path {
        var path = line(offset: offset)
        path.addLine(to: CGPoint(x: size.width, y: size.height + 60))
        path.addLine(to: CGPoint(x: 0, y: size.height + 60))
        path.closeSubpath()
        return path
    }

    private func depth(opacity: Double) -> GraphicsContext.Shading {
        .linearGradient(Gradient(colors: [colors.top.opacity(opacity), colors.deep.opacity(opacity)]),
                        startPoint: CGPoint(x: 0, y: water.top), endPoint: CGPoint(x: 0, y: max(water.top + 260, size.height)))
    }

    /// Drinks are seen in their own colour. Water itself is the colour of the brand.
    private func tint(_ color: UInt32) -> Color {
        color == BeverageCatalog.waterColor ? colors.top : Color(hex: color)
    }

    private func paintClouds(_ context: GraphicsContext) {
        var inside = context
        inside.clip(to: body(offset: 6))
        for cloud in water.clouds where cloud.color != BeverageCatalog.waterColor {
            let age = (water.clock - cloud.start) / Cloud.life
            guard age >= 0, age < 1 else { continue }
            let spread = 70 + 260 * (1 - pow(1 - age, 2))
            let center = CGPoint(x: cloud.x * size.width, y: water.top + 40 + 130 * age)
            let strength = 0.85 * min(1, age * 9) * pow(1 - age, 1.4)
            let box = CGRect(x: center.x - spread, y: center.y - spread, width: spread * 2, height: spread * 2)
            inside.fill(Path(ellipseIn: box), with: .radialGradient(
                Gradient(colors: [Color(hex: cloud.color).opacity(strength), Color(hex: cloud.color).opacity(0)]),
                center: center, startRadius: 0, endRadius: spread * 0.9))
        }
    }

    /// Two soft beams that lean with the clock.
    private func paintLight(_ context: GraphicsContext) {
        var inside = context
        inside.clip(to: body(offset: 0))
        for (place, width) in [(0.18, 70.0), (0.62, 110.0)] {
            let sway = water.isMoving ? sin(water.clock * 0.35 + place * 6) * 24 : 0
            let x = place * size.width + sway
            var beam = Path()
            beam.move(to: CGPoint(x: x, y: water.top))
            beam.addLine(to: CGPoint(x: x + width, y: water.top))
            beam.addLine(to: CGPoint(x: x + width - 120, y: water.top + 420))
            beam.addLine(to: CGPoint(x: x - 190, y: water.top + 420))
            beam.closeSubpath()
            inside.fill(beam, with: .linearGradient(Gradient(colors: [.white.opacity(0.13), .white.opacity(0)]),
                                                    startPoint: CGPoint(x: x, y: water.top), endPoint: CGPoint(x: x, y: water.top + 400)))
        }
    }

    private func paint(_ pour: Pour, _ context: GraphicsContext) {
        let age = water.clock - pour.start
        let end = water.surfaceY(at: pour.x) + 10
        let head = min(end, Pour.fallen(after: age))
        let tail = age > pour.length ? Pour.fallen(after: age - pour.length) : -20
        guard tail < head else { return }
        let x = pour.x * size.width
        var stream = Path()
        let steps = 14
        var left: [CGPoint] = [], right: [CGPoint] = []
        for i in 0...steps {
            let y = tail + (head - tail) * CGFloat(i) / CGFloat(steps)
            // A falling stream gets thinner, and it never hangs quite still.
            let half = 11 - 5 * min(1, max(0, y / max(end, 1)))
            let sway = sin(y * 0.03 - age * 14) * 1.6
            left.append(CGPoint(x: x + sway - half, y: y))
            right.append(CGPoint(x: x + sway + half, y: y))
        }
        stream.addLines(left + right.reversed())
        stream.closeSubpath()
        context.fill(stream, with: .color(tint(pour.color)))
        var shine = Path()
        shine.addLines(left.map { CGPoint(x: $0.x + 4, y: $0.y) })
        context.stroke(shine, with: .color(.white.opacity(0.45)), lineWidth: 2)
    }

    // MARK: Who floats

    private func paint(_ friend: Critter, _ context: GraphicsContext) {
        let image = context.resolve(Image(friend.imageName))
        let height = water.friendHeight
        let width = height * image.size.width / max(image.size.height, 1)
        let fit = friend.float
        var layer = context
        layer.translateBy(x: water.friendX * size.width, y: water.float.y - 2)
        layer.rotate(by: .radians(water.float.angle))
        let ring = SwimRing(half: height * fit.ring)
        if fit.hasRing { ring.paintBack(layer) }
        let box = CGRect(x: -width * fit.center, y: -height * fit.waist, width: width, height: height)
        layer.draw(image, in: box)
        if let face = FriendFace.of(friend.id) { paint(face, in: box, layer) }
        if fit.hasRing { ring.paintFront(layer) }
    }

    /// A lid comes down over each eye. After a drink the eyes smile.
    private func paint(_ face: FriendFace, in box: CGRect, _ context: GraphicsContext) {
        let closed = water.isSmiling ? 1 : water.blink
        guard closed > 0.05 else { return }
        let half = CGSize(width: box.height * 0.029, height: box.height * 0.033)
        for eye in face.eyes {
            let center = CGPoint(x: box.minX + eye.x * box.width, y: box.minY + eye.y * box.height)
            var lid = context
            lid.clip(to: Path(ellipseIn: CGRect(x: center.x - half.width, y: center.y - half.height, width: half.width * 2, height: half.height * 2)))
            lid.fill(Path(CGRect(x: center.x - half.width, y: center.y - half.height, width: half.width * 2, height: half.height * 2 * closed)),
                     with: .color(Color(hex: face.lid)))
            let bend: CGFloat = water.isSmiling ? -half.height * 1.3 : half.height * 0.5
            let y = water.isSmiling ? center.y + half.height * 0.35 : center.y - half.height + half.height * 2 * closed * 0.8
            var lash = Path()
            lash.move(to: CGPoint(x: center.x - half.width * 0.85, y: y))
            lash.addQuadCurve(to: CGPoint(x: center.x + half.width * 0.85, y: y), control: CGPoint(x: center.x, y: y + bend))
            context.stroke(lash, with: .color(Color(hex: 0x5B2D22)), style: StrokeStyle(lineWidth: box.height * 0.0115, lineCap: .round))
        }
    }

    private func paintBottle(_ context: GraphicsContext) {
        var layer = context
        layer.translateBy(x: water.bottleX * size.width, y: water.bottle.y + 2)
        layer.rotate(by: .radians(water.bottle.angle + 1.2))
        LetterBottle().paint(layer)
    }
}
