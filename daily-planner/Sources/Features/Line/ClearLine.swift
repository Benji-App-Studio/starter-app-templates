import SwiftUI

/// All is folded: birds land on the empty rope one after another and Lumi jumps.
struct ClearLine: View {
    let count: Int
    let onClose: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now

    var body: some View {
        Button(action: onClose) {
            VStack(spacing: Theme.Spacing.sm) {
                TimelineView(.animation(paused: reduceMotion)) { timeline in
                    scene(reduceMotion ? 10 : timeline.date.timeIntervalSince(start))
                }
                .frame(height: 150)
                .clipped()
                Text("The line is clear")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                Text(count == 1 ? "One thing folded today." : "\(count) things folded today.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .card()
        }
        .buttonStyle(PressStyle(scale: 0.99))
        .accessibilityHint("Closes")
        .padding(Theme.Spacing.gutter)
        .task {
            AccessibilityNotification.Announcement("The line is clear").post()
            try? await Task.sleep(for: .seconds(5))
            if !Task.isCancelled { onClose() }
        }
    }

    private func scene(_ time: Double) -> some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            // Each landing bird makes the rope dip once.
            let dip = (0..<5).reduce(0.0) { sum, index in
                let since = time - landing(index)
                return since > 0 ? sum + 5 * exp(-4 * since) * cos(since * 14) : sum
            }
            let curve = RopeCurve(from: 10, to: width - 10, y: 104, sag: 8 + dip)
            Canvas { context, _ in
                context.rope(curve.path())
                context.pulley(at: CGPoint(x: 10, y: 104))
                context.pulley(at: CGPoint(x: width - 10, y: 104))
            }
            ForEach(0..<5, id: \.self) { index in
                let place = [0.14, 0.27, 0.73, 0.86, 0.38][index]
                let x = width * place
                let left = max(landing(index) - time, 0)
                Bird(looksLeading: index > 1 && index < 4, flap: left > 0 ? sin(time * 34) : 0)
                    .frame(width: 30, height: 27)
                    .position(x: x + (index > 1 && index < 4 ? 1 : -1) * left * 190, y: curve.height(at: x) - 13 - left * left * 130)
                    .opacity(left > 0.95 ? 0 : 1)
            }
            let hop = abs(sin(max(time - 0.5, 0) * 5.2)) * 24 * (time < 3.5 ? 1 : 0)
            Image(decorative: "lumi-cheer")
                .resizable()
                .scaledToFit()
                .frame(width: 84, height: 84)
                .position(x: width / 2, y: curve.height(at: width / 2) - 40 - (reduceMotion ? 0 : hop))
        }
        .accessibilityHidden(true)
    }

    private func landing(_ index: Int) -> Double { 0.9 + Double(index) * 0.32 }
}
