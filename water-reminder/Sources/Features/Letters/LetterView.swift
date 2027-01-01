import SwiftUI

/// A letter from a bottle. The paper unrolls from its top edge.
struct LetterView: View {
    let tip: Tip
    @Environment(Rewards.self) private var rewards
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isOpen = false

    private let paper = Color(light: 0xFFF8E7, dark: 0x2A2A24)
    private let roll = Color(light: 0xF0DFB8, dark: 0x45432F)

    var body: some View {
        SheetPage(title: "A letter") {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Image(tip.art)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 210)
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: 10))
                    .accessibilityHidden(true)
                Text(tip.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                ForEach(tip.pages, id: \.self) { page in
                    Text(page).font(Theme.Typeface.body).foregroundStyle(Theme.ink).lineSpacing(3)
                }
                Text("General advice, not medical advice.")
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.secondary)
            }
            .padding(Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.sm)
            .background(paper)
            .modifier(Unroll(share: isOpen ? 1 : 0.06, roll: roll))
        }
        .onAppear {
            rewards.markRead(tip)
            guard !reduceMotion, settings.animations else { isOpen = true; return }
            withAnimation(.smooth(duration: 0.95).delay(0.25)) { isOpen = true }
        }
    }
}

/// Shows the top part of the paper, with the rest rolled up at its lower edge.
private struct Unroll: ViewModifier, Animatable {
    var share: CGFloat
    let roll: Color

    var animatableData: CGFloat {
        get { share }
        set { share = newValue }
    }

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { box in
                    // The roll gets thinner as the paper runs out of it.
                    let thick = 10 + 26 * (1 - share)
                    Capsule()
                        .fill(LinearGradient(colors: [roll, roll.mix(with: .white, by: 0.35), roll], startPoint: .top, endPoint: .bottom))
                        .frame(height: thick)
                        .offset(y: max(thick, box.size.height * share) - thick)
                    Capsule().fill(roll).frame(height: 10)
                }
            }
            .mask(alignment: .top) {
                GeometryReader { box in
                    Rectangle().frame(height: max(36, box.size.height * share))
                }
            }
    }
}
