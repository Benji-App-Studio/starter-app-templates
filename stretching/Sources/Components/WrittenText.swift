import SwiftUI

/// Words that write themselves in, letter by letter, each time they change. The old words go first and
/// quickly, so two sentences are never on top of each other. With Reduce Motion on they cross-fade.
///
/// The whole sentence is laid out from the start, so no word jumps to the next line.
struct WrittenText: View {
    let text: String
    /// Seconds before the first letter.
    var delay: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Written(text: text, delay: delay, isAnimated: !reduceMotion)
                .id(text)
                .transition(.asymmetric(insertion: reduceMotion ? .opacity.animation(Motion.step.delay(0.15)) : .identity,
                                        removal: .opacity.animation(Motion.wordsOut)))
        }
        .animation(Motion.step, value: text)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

private struct Written: View {
    let text: String
    let delay: Double
    let isAnimated: Bool
    @State private var progress: Double = 0

    var body: some View {
        Text(text)
            .textRenderer(InkRenderer(progress: isAnimated ? progress : 1))
            .onAppear {
                guard isAnimated else { return }
                withAnimation(Motion.write.delay(delay + 0.16)) { progress = 1 }
            }
    }
}

/// Draws the letters one after another. Each one rises a little as it comes in.
private struct InkRenderer: TextRenderer, Animatable {
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        guard progress < 1 else {
            for line in layout { context.draw(line) }
            return
        }
        let letters = layout.flatMap { line in line.flatMap { run in run.map { $0 } } }
        let count = Double(max(letters.count, 1))
        for (index, letter) in letters.enumerated() {
            let start = Double(index) / count * 0.72
            let amount = min(max((progress - start) / 0.28, 0), 1)
            guard amount > 0 else { continue }
            var ink = context
            ink.opacity = amount
            ink.translateBy(x: 0, y: (1 - amount) * 5)
            ink.draw(letter)
        }
    }
}
