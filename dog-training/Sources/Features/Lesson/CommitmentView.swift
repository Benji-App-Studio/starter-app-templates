import SwiftUI

/// "Dog parent commitment": five pledge cards, each answered "I do", then confetti and the
/// training passport, issued today.
struct CommitmentView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var finished = false
    @State private var pledges = 0

    private let cards = CommitmentConfig.pledges

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                ChromeButton(symbol: "chevron.down", label: "Close") { dismiss() }
                PageProgress(count: cards.count, current: finished ? cards.count - 1 : index)
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            ZStack {
                if finished {
                    CelebrationPage(pose: .trophy, title: "Welcome to the pack!",
                                    message: "\(model.dog.name)'s training passport is issued. Every course you finish adds a stamp.",
                                    button: "See the passport", showsConfetti: true) {
                        model.showsProfile = true
                        dismiss()
                    }
                    .transition(.opacity)
                } else {
                    card(cards[index])
                        .id(index)
                        .transition(Motion.pageTransition(forward: true, reduceMotion: reduceMotion))
                }
            }
            .frame(maxHeight: .infinity)
            .clipped()
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.screen, value: index)
        .animation(Motion.screen, value: finished)
        .sensoryFeedback(.impact(weight: .medium), trigger: pledges)
        .sensoryFeedback(.success, trigger: finished)
    }

    private func card(_ pledge: LessonPage) -> some View {
        VStack(spacing: Theme.Spacing.xl) {
            Text("Dog parent commitment")
                .font(Theme.Typeface.badge)
                .foregroundStyle(Theme.accent)
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.md) {
                if let pose = pledge.pose { Mascot(pose: pose, size: Theme.Size.stepArt) }
                Text("I promise to")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                Text(pledge.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(pledge.text)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            .padding(Theme.Spacing.xl)
            .frame(maxWidth: .infinity)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            Spacer(minLength: 0)
            PrimaryButton(title: "I do", action: takePledge)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
    }

    private func takePledge() {
        pledges += 1
        if index < cards.count - 1 {
            index += 1
        } else {
            if model.passportIssued == nil { model.passportIssued = .now }
            finished = true
        }
    }
}
