import SwiftUI

/// Two hand-drawn weight curves: a generic plan that drops then rebounds, and yours that eases down.
struct YoYoChart: View {
    var progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Weight")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            GeometryReader { proxy in
                let size = proxy.size
                ZStack {
                    curve(size, points: [0.15, 0.7, 0.85, 0.3, 0.1])
                        .trim(from: 0, to: progress)
                        .stroke(Theme.muted.opacity(0.6), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [6, 6]))
                    curve(size, points: [0.15, 0.32, 0.5, 0.66, 0.78])
                        .trim(from: 0, to: progress)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                }
            }
            HStack(spacing: Theme.Spacing.md) {
                legend(Theme.muted, "Generic plan")
                legend(Theme.accent, "Your \(AppConfig.name) plan")
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Chart: a generic plan drops then rebounds; your plan comes down steadily.")
    }

    /// Points are drops from the top (0 high weight, 1 low weight) at even x positions.
    private func curve(_ size: CGSize, points: [Double]) -> Path {
        Path { path in
            let step = size.width / CGFloat(points.count - 1)
            let pts = points.enumerated().map { CGPoint(x: CGFloat($0.offset) * step, y: size.height * $0.element) }
            path.move(to: pts[0])
            for index in 1..<pts.count {
                let prev = pts[index - 1], next = pts[index]
                let mid = CGPoint(x: (prev.x + next.x) / 2, y: (prev.y + next.y) / 2)
                path.addQuadCurve(to: mid, control: prev)
                if index == pts.count - 1 { path.addQuadCurve(to: next, control: mid) }
            }
        }
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text).font(Theme.Typeface.caption).foregroundStyle(Theme.body)
        }
    }
}
