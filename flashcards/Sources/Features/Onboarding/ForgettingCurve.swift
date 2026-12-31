import SwiftUI

/// An illustrative forgetting curve, and the saw-tooth it becomes with reviews. Progress draws both.
struct ForgettingCurve: View, Animatable {
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: 0, y: size.height))
                    path.addLine(to: CGPoint(x: size.width, y: size.height))
                }
                .stroke(Theme.hairline, lineWidth: 1.5)
                forgetting(size)
                    .trim(from: 0, to: min(1, progress * 2))
                    .stroke(Theme.muted, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [2, 7]))
                reviewing(size)
                    .trim(from: 0, to: max(0, progress * 2 - 1))
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Chart: memory drops fast without review and stays high with spaced reviews")
    }

    private func point(_ time: Double, _ kept: Double, _ size: CGSize) -> CGPoint {
        CGPoint(x: size.width * time, y: size.height * (1 - 0.94 * kept))
    }

    private func forgetting(_ size: CGSize) -> Path {
        Path { path in
            path.move(to: point(0, 1, size))
            for step in 1...60 {
                let time = Double(step) / 60
                path.addLine(to: point(time, exp(-time * 4), size))
            }
        }
    }

    private func reviewing(_ size: CGSize) -> Path {
        let reviews = [0, 0.12, 0.3, 0.58, 1]
        let strengths = [4, 2.2, 1.1, 0.5]
        return Path { path in
            path.move(to: point(0, 1, size))
            for (index, strength) in strengths.enumerated() {
                let (start, end) = (reviews[index], reviews[index + 1])
                for step in 0...20 {
                    let time = start + (end - start) * Double(step) / 20
                    path.addLine(to: point(time, exp(-(time - start) * strength), size))
                }
            }
        }
    }
}
