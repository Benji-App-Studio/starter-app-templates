import SwiftUI

/// The benefit pills on steps 2 and 3. On step 2 they float in a loose cloud; on step 3 they fall
/// and come to rest in a tilted pile at the bottom.
struct BenefitPills: View {
    var tumbled = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false
    @State private var fallen = false

    private static let pills: [(title: String, icon: String)] = [
        ("Sleep", "icon-moon"), ("Mood", "icon-sun"), ("Energy", "icon-bolt"), ("Focus", "icon-focus"),
        ("Stress", "icon-wind"), ("Heart", "icon-heart"), ("Calm", "icon-leaf"), ("Stamina", "icon-mountain"),
    ]
    /// Tilt per pill: a slight lean while floating, a real tilt once fallen.
    private static let tilt: [Double] = [-10, 8, -5, 12, -14, 6, -7, 11]
    private static let lean: [Double] = [-3, 2, 3, -2, 2, -3, -2, 3]

    var body: some View {
        PillScatter(piled: fallen) {
            ForEach(Array(Self.pills.enumerated()), id: \.offset) { index, pill in
                HStack(spacing: Theme.Spacing.xs) {
                    IconImage(name: pill.icon, size: 24)
                    Text(pill.title)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .lineLimit(1)
                }
                .foregroundStyle(Theme.Dusk.ink)
                .padding(.leading, Theme.Spacing.sm)
                .padding(.trailing, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.Dusk.glass, in: .capsule)
                .overlay { Capsule().strokeBorder(Theme.Dusk.cardStroke, lineWidth: 1) }
                .rotationEffect(.degrees(reduceMotion ? 0 : (fallen ? Self.tilt[index] : Self.lean[index])))
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .opacity(shown ? 1 : 0)
        .offset(y: shown || reduceMotion ? 0 : Motion.rise)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sleep, mood, energy, focus, stress, heart, calm and stamina")
        .task {
            withAnimation(Motion.gated(.smooth(duration: 0.7), reduceMotion: reduceMotion)) { shown = true }
            guard tumbled else { return }
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 0 : 450))
            withAnimation(Motion.gated(.easeIn(duration: 0.55), reduceMotion: reduceMotion)) { fallen = true }
        }
    }
}
