import SwiftUI

/// The time a candle burned, written by its smoke: letter after letter it comes up from below, out of a blur, and
/// drifts away the same way.
struct SmokeWords: View {
    let interval: TimeInterval
    let isMoving: Bool
    @State private var written = 0.0
    @State private var gone = 0.0

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text("It burned for").font(Theme.Typeface.note.weight(.semibold))
            Text(FastFormat.duration(interval))
                .font(Theme.Typeface.time)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .foregroundStyle(Color(hex: 0xFFF3E0))
        .textRenderer(SmokeRenderer(written: written, gone: gone))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("The candle is out. It burned for \(FastFormat.spoken(interval)).")
        .task {
            guard isMoving else { return written = 1 }
            withAnimation(.linear(duration: 1.7).delay(0.5)) { written = 1 }
            try? await Task.sleep(for: .seconds(2.75))
            withAnimation(.easeIn(duration: 0.7)) { gone = 1 }
        }
    }
}

private struct SmokeRenderer: TextRenderer, Animatable {
    var written: Double
    var gone: Double

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(written, gone) }
        set { written = newValue.first; gone = newValue.second }
    }

    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        let letters = layout.flatMap { $0 }.flatMap { $0 }
        let count = Double(max(letters.count, 1))
        for (index, letter) in letters.enumerated() {
            let place = Double(index) / count
            let come = min(1, max(0, (written * 1.6 - place) / 0.6))
            let leave = min(1, max(0, (gone * 1.5 - place * 0.5)))
            let soft = (1 - come) + leave
            var copy = context
            copy.opacity = come * (1 - leave)
            if soft > 0.01 { copy.addFilter(.blur(radius: 11 * soft)) }
            copy.translateBy(x: sin(place * 9 + soft * 4) * 10 * soft, y: 46 * (1 - come) * (1 - come) - 30 * leave)
            copy.draw(letter)
        }
    }
}
