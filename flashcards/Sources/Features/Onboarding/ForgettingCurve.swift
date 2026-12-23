import SwiftUI

/// An illustrative forgetting curve and the saw-tooth you get with reviews.
struct ForgettingCurve: View {
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: 0, y: size.height))
                    path.addLine(to: CGPoint(x: size.width, y: size.height))
                }
                .stroke(Theme.hairline, lineWidth: 1)

                Path { path in
                    for step in 0...60 {
                        let t = Double(step) / 60
                        let retention = exp(-t * 4)
                        let point = CGPoint(x: size.width * t, y: size.height * (1 - 0.9 * retention))
                        if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
                    }
                }
                .stroke(Theme.muted, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [4, 4]))

                Path { path in
                    let reviews: [Double] = [0, 0.12, 0.3, 0.58]
                    let strengths: [Double] = [4, 2.2, 1.1, 0.5]
                    for (index, start) in reviews.enumerated() {
                        let end = index + 1 < reviews.count ? reviews[index + 1] : 1
                        for step in 0...20 {
                            let t = start + (end - start) * Double(step) / 20
                            let retention = exp(-(t - start) * strengths[index])
                            let point = CGPoint(x: size.width * t, y: size.height * (1 - 0.9 * retention))
                            if index == 0 && step == 0 { path.move(to: point) } else { path.addLine(to: point) }
                        }
                    }
                }
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            }
        }
        // Labels sit at fixed points on the chart, so they stop growing here; VoiceOver reads the label below.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Chart: memory drops fast without review and stays high with spaced reviews")
    }
}
