import SwiftUI

/// Red wax with the tally mark pressed into it. It closes an envelope whose goal is reached, and the
/// envelope of the price page.
struct WaxSeal: View {
    /// 0 is above the paper, 1 is pressed on.
    var pressed = 1.0

    var body: some View {
        ZStack {
            WaxShape().fill(Theme.wax)
            WaxShape().fill(LinearGradient(colors: [.white.opacity(0.22), .clear, .black.opacity(0.16)], startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle().scale(0.7).stroke(.black.opacity(0.16), lineWidth: 1.5)
            Circle().scale(0.7).stroke(.white.opacity(0.18), lineWidth: 1).offset(x: 0.7, y: 0.9)
            GeometryReader { proxy in
                TallyShape()
                    .stroke(Theme.onWax, style: StrokeStyle(lineWidth: max(proxy.size.width * 0.045, 1.5), lineCap: .round))
                    .frame(width: proxy.size.width * 0.36, height: proxy.size.height * 0.32)
                    .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            }
        }
        .compositingGroup()
        .shadow(color: Theme.shadow, radius: 3 + 14 * (1 - pressed), y: 2 + 16 * (1 - pressed))
        .scaleEffect(1 + 0.9 * (1 - pressed))
        .opacity(min(pressed * 4, 1))
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// Four strokes and one across.
nonisolated struct TallyShape: Shape {
    /// How many of the five strokes are drawn; a part draws a part of a stroke.
    var count: Double = 5
    var animatableData: Double {
        get { count }
        set { count = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for index in 0..<4 {
            let part = min(max(count - Double(index), 0), 1)
            guard part > 0 else { continue }
            let x = rect.minX + rect.width * (0.08 + 0.28 * CGFloat(index))
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.minY + rect.height * part))
        }
        let across = min(max(count - 4, 0), 1)
        if across > 0 {
            let start = CGPoint(x: rect.minX - rect.width * 0.08, y: rect.maxY - rect.height * 0.2)
            let end = CGPoint(x: rect.maxX + rect.width * 0.08, y: rect.minY + rect.height * 0.2)
            path.move(to: start)
            path.addLine(to: CGPoint(x: start.x + (end.x - start.x) * across, y: start.y + (end.y - start.y) * across))
        }
        return path
    }
}

/// A round of wax with an uneven edge.
nonisolated struct WaxShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        for step in 0...72 {
            let angle = Double(step) / 72 * 2 * .pi
            let edge = radius * (0.93 + 0.035 * sin(angle * 5 + 0.6) + 0.03 * sin(angle * 8 + 2))
            let point = CGPoint(x: center.x + edge * cos(angle), y: center.y + edge * sin(angle))
            if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}
