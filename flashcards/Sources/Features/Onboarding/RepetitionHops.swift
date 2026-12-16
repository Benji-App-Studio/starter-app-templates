import SwiftUI

/// Dots joined by growing arcs, ending in "Learned!".
struct RepetitionHops: View {
    let labels: [String]

    var body: some View {
        GeometryReader { proxy in
            let count = labels.count + 1
            let step = proxy.size.width / CGFloat(count)
            let baseline = proxy.size.height - 36
            ZStack(alignment: .topLeading) {
                Path { path in
                    for index in 0..<labels.count {
                        let start = CGPoint(x: step * (CGFloat(index) + 0.5), y: baseline)
                        let end = CGPoint(x: step * (CGFloat(index) + 1.5), y: baseline)
                        let lift = baseline * (0.25 + 0.15 * CGFloat(index))
                        path.move(to: start)
                        path.addQuadCurve(to: end, control: CGPoint(x: (start.x + end.x) / 2, y: baseline - lift))
                    }
                }
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [5, 5]))

                ForEach(0..<count, id: \.self) { index in
                    let isLast = index == labels.count
                    VStack(spacing: Theme.Spacing.xxs) {
                        Circle()
                            .fill(isLast ? Theme.success : Theme.accent)
                            .frame(width: 14, height: 14)
                        Text(index == 0 ? "Today" : labels[index - 1])
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.secondary)
                            .fixedSize()
                    }
                    .position(x: step * (CGFloat(index) + 0.5), y: baseline + 12)
                }
                Text("Learned!")
                    .font(Theme.Typeface.caption.weight(.bold))
                    .foregroundStyle(Theme.success)
                    .fixedSize()
                    .position(x: step * (CGFloat(labels.count) + 0.5), y: 10)
            }
        }
        // Labels sit at fixed points on the chart, so they stop growing here; VoiceOver reads the label below.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Reviews after \(labels.formatted()), then learned")
    }
}
