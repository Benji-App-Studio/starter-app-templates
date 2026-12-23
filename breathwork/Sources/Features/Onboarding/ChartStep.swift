import SwiftUI

/// Step 8: an illustrative chart of a week of practice. Clearly labelled as an illustration.
struct ChartStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    private let calm: [Double] = [0.18, 0.3, 0.38, 0.5, 0.6, 0.7, 0.78]
    private let tension: [Double] = [0.82, 0.74, 0.66, 0.52, 0.44, 0.36, 0.3]

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepText(lead: "Small sessions", emphasis: "add up")
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ZStack {
                    VStack(spacing: 0) {
                        ForEach(0..<4) { _ in
                            Divider().overlay(Theme.Dusk.cardStroke)
                            Spacer()
                        }
                    }
                    ChartCurve(values: tension).trim(from: 0, to: reduceMotion ? 1 : drawn)
                        .stroke(Theme.Dusk.lilac, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [6, 6]))
                    ChartCurve(values: calm).trim(from: 0, to: reduceMotion ? 1 : drawn)
                        .stroke(Theme.Dusk.coral, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                }
                .frame(height: 170)
                .accessibilityHidden(true)
                HStack {
                    Text("Day 1")
                    Spacer()
                    Text("Day 7")
                }
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.Dusk.secondary)
                HStack(spacing: Theme.Spacing.lg) {
                    legend("Feeling calm", Theme.Dusk.coral)
                    legend("Feeling tense", Theme.Dusk.lilac)
                }
            }
            .padding(Theme.Spacing.md)
            .background(Theme.Dusk.card, in: .rect(cornerRadius: Theme.Radius.card))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Illustration: over seven days, feeling calm rises and feeling tense falls.")
            Text("An illustration of how a week of practice often feels, not measured data.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.Dusk.secondary)
                .multilineTextAlignment(.center)
        }
        .onAppear {
            withAnimation(Motion.draw.delay(0.2)) { drawn = 1 }
        }
    }

    private func legend(_ title: String, _ color: Color) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            Capsule().fill(color).frame(width: 18, height: 4)
            Text(title)
        }
        .font(Theme.Typeface.caption)
        .foregroundStyle(Theme.Dusk.ink)
    }
}
