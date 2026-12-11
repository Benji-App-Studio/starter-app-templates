import SwiftUI

/// "Great choice": a high five with a burst of confetti, then the quiz moves on by itself.
/// A tap moves on straight away.
struct CelebrateStep: View {
    let title: String
    let onNext: () -> Void

    @State private var done = 0
    @State private var hasLeft = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Text(title)
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            ArtImage(name: Art.highFive)
                .frame(width: Theme.Size.stepArt, height: Theme.Size.stepArt)
                .background { Circle().fill(Tint.butter.color).padding(-Theme.Spacing.lg) }
                .overlay { ConfettiBurst().frame(width: Theme.Size.heroArt, height: Theme.Size.heroArt) }
                .padding(.vertical, Theme.Spacing.xl)
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.section * 2)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(.rect)
        .onTapGesture(perform: leave)
        .accessibilityAction(named: "Continue", leave)
        .sensoryFeedback(.success, trigger: done)
        .task {
            done += 1
            try? await Task.sleep(for: .seconds(2.2))
            leave()
        }
    }

    private func leave() {
        guard !hasLeft else { return }
        hasLeft = true
        onNext()
    }
}
