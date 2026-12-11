import SwiftUI

/// The floating benefit pills on steps 2 and 3. On step 3 they lie tumbled at the bottom.
struct BenefitPills: View {
    var tumbled = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    private static let pills: [(String, String)] = [
        ("Sleep", "moon.zzz"), ("Mood", "sun.max"), ("Energy", "bolt"), ("Focus", "scope"),
        ("Stress", "wind"), ("Heart", "heart"), ("Calm", "leaf"), ("Stamina", "figure.walk"),
    ]
    /// Tilt and nudge per pill for the tumbled pile.
    private static let tumble: [(Double, CGFloat)] = [
        (-8, 6), (12, -4), (-14, 10), (6, -2), (-4, 8), (16, 0), (-10, -6), (9, 4),
    ]

    var body: some View {
        let rows = [Array(Self.pills[0..<3]), Array(Self.pills[3..<5]), Array(Self.pills[5..<8])]
        VStack(spacing: tumbled ? -6 : Theme.Spacing.md) {
            ForEach(Array(rows.enumerated()), id: \.offset) { r, row in
                HStack(spacing: tumbled ? -4 : Theme.Spacing.md) {
                    ForEach(Array(row.enumerated()), id: \.offset) { c, pill in
                        let index = (r == 0 ? 0 : r == 1 ? 3 : 5) + c
                        Label(pill.0, systemImage: pill.1)
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.Dusk.ink)
                            .padding(.horizontal, Theme.Spacing.md)
                            .padding(.vertical, Theme.Spacing.sm)
                            .background(Theme.Dusk.card, in: .capsule)
                            .overlay { Capsule().strokeBorder(Theme.Dusk.cardStroke, lineWidth: 1) }
                            .rotationEffect(.degrees(tumbled && shown ? Self.tumble[index].0 : 0))
                            .offset(y: tumbled && shown ? Self.tumble[index].1 : 0)
                            .offset(x: !tumbled && r == 1 ? 24 : 0)
                    }
                }
            }
        }
        .opacity(shown ? 1 : 0)
        .offset(y: shown || reduceMotion ? 0 : Motion.rise)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sleep, mood, energy, focus, stress, heart, calm and stamina")
        .onAppear {
            withAnimation(Motion.gated(.smooth(duration: 0.7), reduceMotion: reduceMotion)) { shown = true }
        }
    }
}
