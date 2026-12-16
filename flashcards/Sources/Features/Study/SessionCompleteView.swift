import SwiftUI

struct SessionCompleteView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false
    let learned: Int
    let remaining: Int
    let canContinue: Bool
    let onContinue: () -> Void
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()
            ZStack {
                if shown {
                    Image("art-badge")
                        .resizable()
                        .scaledToFit()
                        .transition(Motion.pop(reduceMotion: reduceMotion))
                }
            }
            .frame(width: 140, height: 140)
            .background { SoftGlow(size: 300) }
            .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Nice work.")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                Text(message)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            VStack(spacing: Theme.Spacing.sm) {
                if canContinue {
                    PrimaryButton(title: "Continue studying", action: onContinue)
                    Button { onDone() } label: {
                        Text("Done")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.accent)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                            .contentShape(.rect)
                    }
                } else {
                    PrimaryButton(title: "Done", action: onDone)
                }
            }
        }
        .padding(Theme.Spacing.gutter)
        .onAppear { withAnimation(Motion.flip) { shown = true } }
    }

    private var message: String {
        let terms = learned == 1 ? "1 term" : "\(learned) terms"
        if remaining <= 0 { return "You just learned \(terms), and every card in this deck is mastered." }
        let cards = remaining == 1 ? "1 card" : "\(remaining) cards"
        return "You just learned \(terms)! \(cards) left to master. Keep going."
    }
}
