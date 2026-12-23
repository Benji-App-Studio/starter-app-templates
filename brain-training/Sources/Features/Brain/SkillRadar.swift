import SwiftUI

/// Six spokes, one per skill, filled out to each skill score. Draws in once.
struct SkillRadar: View {
    let scores: [SkillCategory: Int]

    @State private var drawn = false

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            let radius = size / 2 - Theme.Spacing.section
            ZStack {
                ForEach([0.25, 0.5, 0.75, 1.0], id: \.self) { ring in
                    polygon(center: center, radius: radius, values: Array(repeating: ring, count: 6))
                        .stroke(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
                polygon(center: center, radius: radius, values: values(drawn: drawn))
                    .fill(Theme.accent.opacity(0.25))
                polygon(center: center, radius: radius, values: values(drawn: drawn))
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.selected, lineJoin: .round))
                ForEach(Array(SkillCategory.allCases.enumerated()), id: \.element) { index, category in
                    let point = self.point(center: center, radius: radius + Theme.Spacing.md, index: index, value: 1)
                    Image(systemName: category.symbol)
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(category.color)
                        .position(point)
                }
            }
        }
        .frame(height: Theme.Size.radar)
        .onAppear { drawn = true }
        .motion(Motion.draw, value: drawn)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(SkillCategory.allCases.map { "\($0.title) \(scores[$0] ?? 0)" }.joined(separator: ", "))
    }

    private func values(drawn: Bool) -> [Double] {
        SkillCategory.allCases.map { drawn ? max(0.04, Double(scores[$0] ?? 0) / 100) : 0.04 }
    }

    private func point(center: CGPoint, radius: CGFloat, index: Int, value: Double) -> CGPoint {
        let angle = Double(index) / 6 * 2 * .pi - .pi / 2
        return CGPoint(x: center.x + cos(angle) * radius * value, y: center.y + sin(angle) * radius * value)
    }

    private func polygon(center: CGPoint, radius: CGFloat, values: [Double]) -> Path {
        Path { path in
            for (index, value) in values.enumerated() {
                let point = point(center: center, radius: radius, index: index, value: value)
                if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            path.closeSubpath()
        }
    }
}
