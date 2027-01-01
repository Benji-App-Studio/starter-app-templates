import SwiftUI

/// Draws Berry from a pose. All measures are on a 630 × 720 sheet with the feet near y = 680.
nonisolated enum BerryArt {
    /// The sheet with room around it for raised arms and a jump.
    static let sheet = CGSize(width: 700, height: 790)
    private static let margin = CGSize(width: 38, height: 90)

    private static let line = Color(hex: 0x4A1F40)
    private static let skin = Color(hex: 0xF56B58)
    private static let shade = Color(hex: 0xE95443)
    private static let leaf = Color(hex: 0x74BC72)
    private static let leafLight = Color(hex: 0x97D08E)
    private static let seed = Color(hex: 0xFFD08A)
    private static let cheek = Color(hex: 0xFF9C8C)
    private static let tongue = Color(hex: 0xFF8C86)

    /// `halo` is the sticker edge that keeps the dark lines in view on a dark ground.
    static func draw(_ pose: BerryPose, in context: GraphicsContext, size: CGSize, halo: Color?) {
        var context = context
        let scale = min(size.width / sheet.width, size.height / sheet.height)
        context.translateBy(x: (size.width - sheet.width * scale) / 2, y: size.height - sheet.height * scale)
        context.scaleBy(x: scale, y: scale)
        context.translateBy(x: margin.width, y: margin.height)
        if let halo {
            figure(pose, in: context, edge: halo)
        }
        figure(pose, in: context, edge: nil)
    }

    private static func figure(_ pose: BerryPose, in context: GraphicsContext, edge: Color?) {
        let extra = edge == nil ? 0.0 : 18.0
        let ink = edge ?? line
        for (hip, step, side) in [(222.0, pose.leftStep, -1.0), (332.0, pose.rightStep, 1.0)] {
            let foot = CGPoint(x: hip + side * 4 + step.width, y: 666 - step.height)
            var leg = Path()
            leg.move(to: CGPoint(x: hip, y: 556 - pose.lift))
            leg.addQuadCurve(to: foot, control: CGPoint(x: hip + step.width * 0.1, y: 612 - pose.lift * 0.6 - step.height * 0.4))
            leg.addLine(to: CGPoint(x: foot.x + side * 34, y: foot.y + 12))
            context.stroke(leg, with: .color(ink), style: StrokeStyle(lineWidth: 15 + extra, lineCap: .round, lineJoin: .round))
        }
        var body = context
        body.translateBy(x: 276, y: 575 - pose.lift)
        body.rotate(by: .degrees(pose.tilt))
        body.scaleBy(x: 1 + pose.squash * 0.8, y: 1 - pose.squash)
        body.translateBy(x: -276, y: -575)
        arm(from: CGPoint(x: 92, y: 424), to: pose.leftHand, bend: pose.leftBend, turn: pose.leftTurn, side: -1, in: body, ink: ink, extra: extra)
        if pose.rightHand.x > 440 {
            arm(from: CGPoint(x: 466, y: 412), to: pose.rightHand, bend: pose.rightBend, turn: pose.rightTurn, side: 1, in: body, ink: ink, extra: extra)
        }
        fruit(pose, in: body, edge: edge, extra: extra)
        // Hands that come in front of the body are drawn again, over it.
        if pose.leftHand.x > 110 {
            arm(from: CGPoint(x: 92, y: 424), to: pose.leftHand, bend: pose.leftBend, turn: pose.leftTurn, side: -1, in: body, ink: ink, extra: extra)
        }
        if pose.rightHand.x <= 440 {
            arm(from: CGPoint(x: 466, y: 412), to: pose.rightHand, bend: pose.rightBend, turn: pose.rightTurn, side: 1, in: body, ink: ink, extra: extra)
        }
    }

    private static func arm(from shoulder: CGPoint, to hand: CGPoint, bend: Double, turn: Double, side: Double,
                            in context: GraphicsContext, ink: Color, extra: Double) {
        let middle = CGPoint(x: (shoulder.x + hand.x) / 2, y: (shoulder.y + hand.y) / 2)
        let along = CGVector(dx: hand.x - shoulder.x, dy: hand.y - shoulder.y)
        let length = max(1, hypot(along.dx, along.dy))
        let control = CGPoint(x: middle.x - along.dy / length * bend * side, y: middle.y + along.dx / length * bend * side)
        var path = Path()
        path.move(to: shoulder)
        path.addQuadCurve(to: hand, control: control)
        context.stroke(path, with: .color(ink), style: StrokeStyle(lineWidth: 15 + extra, lineCap: .round))
        var palm = context
        palm.translateBy(x: hand.x, y: hand.y)
        palm.rotate(by: .degrees(turn))
        palm.scaleBy(x: -side, y: 1)
        let grow = extra / 2
        palm.fill(Path(roundedRect: CGRect(x: -19 - grow, y: -14 - grow, width: 38 + extra, height: 58 + extra), cornerRadius: 19 + grow), with: .color(ink))
        var thumb = Path()
        thumb.move(to: CGPoint(x: 10, y: 4))
        thumb.addLine(to: CGPoint(x: 28, y: 14))
        palm.stroke(thumb, with: .color(ink), style: StrokeStyle(lineWidth: 15 + extra, lineCap: .round))
    }

    private static func fruit(_ pose: BerryPose, in context: GraphicsContext, edge: Color?, extra: Double) {
        let stroke = StrokeStyle(lineWidth: 11 + extra, lineCap: .round, lineJoin: .round)
        var crown = context
        crown.translateBy(x: 276, y: 180)
        crown.rotate(by: .degrees(pose.leaves))
        crown.translateBy(x: -276, y: -180)
        if let edge {
            context.stroke(skinPath, with: .color(edge), style: stroke)
            crown.stroke(leafPath, with: .color(edge), style: stroke)
            crown.stroke(stemPath, with: .color(edge), style: stroke)
            return
        }
        context.fill(skinPath, with: .color(skin))
        var inside = context
        inside.clip(to: skinPath)
        inside.fill(shadePath, with: .color(shade))
        for spot in seeds {
            inside.fill(Path(ellipseIn: CGRect(x: spot.x - 7, y: spot.y - 11, width: 14, height: 22)), with: .color(seed))
        }
        var shine = Path()
        shine.move(to: CGPoint(x: 108, y: 262))
        shine.addQuadCurve(to: CGPoint(x: 126, y: 222), control: CGPoint(x: 110, y: 238))
        inside.stroke(shine, with: .color(.white.opacity(0.42)), style: StrokeStyle(lineWidth: 28, lineCap: .round))
        context.stroke(skinPath, with: .color(line), style: stroke)
        crown.fill(stemPath, with: .color(leaf))
        crown.stroke(stemPath, with: .color(line), style: stroke)
        crown.fill(leafPath, with: .color(leaf))
        var light = crown
        light.clip(to: leafPath)
        var rim = Path()
        rim.move(to: CGPoint(x: 112, y: 148))
        rim.addCurve(to: CGPoint(x: 250, y: 140), control1: CGPoint(x: 160, y: 124), control2: CGPoint(x: 220, y: 122))
        rim.move(to: CGPoint(x: 306, y: 140))
        rim.addCurve(to: CGPoint(x: 444, y: 148), control1: CGPoint(x: 336, y: 122), control2: CGPoint(x: 396, y: 124))
        light.stroke(rim, with: .color(leafLight), style: StrokeStyle(lineWidth: 16, lineCap: .round))
        crown.stroke(leafPath, with: .color(line), style: stroke)
        face(pose, in: context)
    }

    private static func face(_ pose: BerryPose, in context: GraphicsContext) {
        var face = context
        face.translateBy(x: pose.look.width, y: pose.look.height)
        for x in [180.0, 372.0] {
            face.fill(Path(ellipseIn: CGRect(x: x - 28, y: 360, width: 56, height: 32)), with: .color(cheek))
        }
        for x in [200.0, 351.0] {
            let open = max(0, pose.eyes)
            if open > 0.25 {
                face.fill(Path(ellipseIn: CGRect(x: x - 18, y: 332 - 18 * open, width: 36, height: 36 * open)), with: .color(line))
            } else {
                let curve = pose.eyes < -0.25 ? 16.0 : -20.0
                var lid = Path()
                lid.move(to: CGPoint(x: x - 20, y: 334 - curve / 3))
                lid.addQuadCurve(to: CGPoint(x: x + 20, y: 334 - curve / 3), control: CGPoint(x: x, y: 334 + curve * 1.3))
                face.stroke(lid, with: .color(line), style: StrokeStyle(lineWidth: 9, lineCap: .round))
            }
        }
        let open = pose.mouth
        if open > 0.12 {
            let drop = 14 + open * 46
            var mouth = Path()
            mouth.move(to: CGPoint(x: 244, y: 366))
            mouth.addQuadCurve(to: CGPoint(x: 307, y: 366), control: CGPoint(x: 276, y: 372))
            mouth.addCurve(to: CGPoint(x: 244, y: 366), control1: CGPoint(x: 306, y: 366 + drop * 1.3), control2: CGPoint(x: 245, y: 366 + drop * 1.3))
            face.fill(mouth, with: .color(line))
            var inside = face
            inside.clip(to: mouth)
            inside.fill(Path(ellipseIn: CGRect(x: 254, y: 362 + drop * 0.55, width: 44, height: 34)), with: .color(tongue))
            face.stroke(mouth, with: .color(line), style: StrokeStyle(lineWidth: 9, lineJoin: .round))
        } else {
            let depth = open < 0 ? -6.0 : 46.0
            var smile = Path()
            smile.move(to: CGPoint(x: 246, y: 368))
            smile.addQuadCurve(to: CGPoint(x: 305, y: 368), control: CGPoint(x: 276, y: 368 + depth * 0.96))
            face.stroke(smile, with: .color(line), style: StrokeStyle(lineWidth: 10, lineCap: .round))
        }
    }

    private static let seeds = [
        CGPoint(x: 276, y: 268), CGPoint(x: 420, y: 246), CGPoint(x: 99, y: 312), CGPoint(x: 452, y: 314), CGPoint(x: 148, y: 431),
        CGPoint(x: 403, y: 430), CGPoint(x: 217, y: 476), CGPoint(x: 331, y: 465), CGPoint(x: 276, y: 518),
    ]

    private static let skinPath = Path { path in
        path.move(to: CGPoint(x: 276, y: 140))
        path.addCurve(to: CGPoint(x: 60, y: 300), control1: CGPoint(x: 120, y: 140), control2: CGPoint(x: 58, y: 212))
        path.addCurve(to: CGPoint(x: 97, y: 430), control1: CGPoint(x: 61, y: 350), control2: CGPoint(x: 74, y: 390))
        path.addCurve(to: CGPoint(x: 276, y: 574), control1: CGPoint(x: 148, y: 520), control2: CGPoint(x: 212, y: 574))
        path.addCurve(to: CGPoint(x: 466, y: 418), control1: CGPoint(x: 344, y: 574), control2: CGPoint(x: 416, y: 508))
        path.addCurve(to: CGPoint(x: 493, y: 296), control1: CGPoint(x: 486, y: 380), control2: CGPoint(x: 494, y: 340))
        path.addCurve(to: CGPoint(x: 276, y: 140), control1: CGPoint(x: 492, y: 206), control2: CGPoint(x: 430, y: 140))
        path.closeSubpath()
    }

    private static let shadePath = Path { path in
        path.move(to: CGPoint(x: 408, y: 150))
        path.addCurve(to: CGPoint(x: 408, y: 424), control1: CGPoint(x: 456, y: 232), control2: CGPoint(x: 456, y: 344))
        path.addCurve(to: CGPoint(x: 170, y: 518), control1: CGPoint(x: 352, y: 520), control2: CGPoint(x: 262, y: 562))
        path.addLine(to: CGPoint(x: 200, y: 600))
        path.addLine(to: CGPoint(x: 520, y: 600))
        path.addLine(to: CGPoint(x: 520, y: 150))
        path.closeSubpath()
    }

    private static let leafPath = Path { path in
        path.move(to: CGPoint(x: 100, y: 143))
        path.addCurve(to: CGPoint(x: 276, y: 146), control1: CGPoint(x: 160, y: 112), control2: CGPoint(x: 238, y: 112))
        path.addCurve(to: CGPoint(x: 452, y: 143), control1: CGPoint(x: 314, y: 112), control2: CGPoint(x: 392, y: 112))
        path.addCurve(to: CGPoint(x: 363, y: 180), control1: CGPoint(x: 434, y: 174), control2: CGPoint(x: 398, y: 186))
        path.addCurve(to: CGPoint(x: 383, y: 244), control1: CGPoint(x: 380, y: 196), control2: CGPoint(x: 386, y: 222))
        path.addCurve(to: CGPoint(x: 276, y: 187), control1: CGPoint(x: 332, y: 248), control2: CGPoint(x: 294, y: 226))
        path.addCurve(to: CGPoint(x: 173, y: 244), control1: CGPoint(x: 258, y: 226), control2: CGPoint(x: 224, y: 248))
        path.addCurve(to: CGPoint(x: 190, y: 180), control1: CGPoint(x: 168, y: 220), control2: CGPoint(x: 174, y: 196))
        path.addCurve(to: CGPoint(x: 100, y: 143), control1: CGPoint(x: 156, y: 186), control2: CGPoint(x: 118, y: 174))
        path.closeSubpath()
    }

    private static let stemPath = Path { path in
        path.move(to: CGPoint(x: 264, y: 146))
        path.addCurve(to: CGPoint(x: 236, y: 54), control1: CGPoint(x: 264, y: 102), control2: CGPoint(x: 252, y: 74))
        path.addCurve(to: CGPoint(x: 272, y: 42), control1: CGPoint(x: 236, y: 42), control2: CGPoint(x: 264, y: 32))
        path.addCurve(to: CGPoint(x: 287, y: 146), control1: CGPoint(x: 288, y: 72), control2: CGPoint(x: 290, y: 104))
        path.closeSubpath()
    }
}

nonisolated extension Color {
    /// A fixed color, 0xRRGGBB, for the drawn figures. Everything else uses `Theme`.
    init(hex: UInt32) {
        self.init(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}
