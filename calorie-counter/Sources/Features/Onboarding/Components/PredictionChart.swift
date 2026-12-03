import SwiftUI

/// From today's weight to the goal: a smooth line on an L axis with the goal in a tooltip.
struct PredictionChart: View {
    let start: String
    let end: String
    let endMonth: String
    var falling = true
    @State private var drawn = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            GeometryReader { proxy in
                let w = proxy.size.width, h = proxy.size.height
                let from = CGPoint(x: 24, y: falling ? 28 : h - 20)
                let to = CGPoint(x: w - 28, y: falling ? h - 20 : 28)
                let line = Path { path in
                    path.move(to: from)
                    path.addCurve(to: to, control1: CGPoint(x: w * 0.45, y: from.y), control2: CGPoint(x: w * 0.55, y: to.y))
                }
                ZStack(alignment: .topLeading) {
                    Path { path in
                        path.move(to: CGPoint(x: 8, y: 0))
                        path.addLine(to: CGPoint(x: 8, y: h))
                        path.addLine(to: CGPoint(x: w, y: h))
                    }
                    .stroke(Theme.muted.opacity(0.5), lineWidth: 2)
                    line.trim(from: 0, to: drawn ? 1 : 0)
                        .stroke(Theme.leaf, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    Circle().strokeBorder(Theme.leaf, lineWidth: 3).background(Circle().fill(Theme.surface))
                        .frame(width: 14, height: 14).position(from)
                    Text(start)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.body)
                        .position(x: from.x + 36, y: from.y - 16)
                    Text(end)
                        .font(Theme.Typeface.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.leaf, in: .capsule)
                        .position(x: to.x - 12, y: to.y - 22)
                        .opacity(drawn ? 1 : 0)
                    Circle().fill(Theme.leaf).frame(width: 12, height: 12).position(to).opacity(drawn ? 1 : 0)
                }
            }
            .frame(height: 170)
            HStack {
                Text("Today")
                Spacer()
                Text(endMonth)
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("From \(start) today to \(end) by \(endMonth)")
        .onAppear {
            withAnimation(reduceMotion ? nil : .smooth(duration: 1.1)) { drawn = true }
        }
    }
}
