import SwiftUI

/// "Dog parent commitment": an intro, then five pledge cards answered "I do" (the last with a
/// heart), then confetti and the training passport, issued today. A single bar with an "n/5"
/// count tracks the pledges.
struct CommitmentView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var started = false
    @State private var index = 0
    @State private var finished = false
    @State private var pledges = 0

    private let cards = CommitmentConfig.pledges

    private var answered: Int { finished ? cards.count : index }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                ChromeButton(symbol: "chevron.down", label: "Close") { dismiss() }
                if started {
                    ProgressBar(value: Double(answered) / Double(cards.count))
                        .accessibilityLabel("Pledges")
                    Text("\(answered)/\(cards.count)")
                        .font(Theme.Typeface.headline.monospacedDigit())
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.numericText(value: Double(answered)))
                        .accessibilityHidden(true)
                } else {
                    Spacer()
                }
            }
            .padding(.leading, Theme.Spacing.xs)
            .padding(.trailing, Theme.Spacing.gutter)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            ZStack {
                if finished {
                    CelebrationPage(pose: .trophy, title: "Welcome to the pack!",
                                    message: "\(model.dog.name)'s training passport is issued. Every course you finish adds a stamp.",
                                    button: "See the passport", showsConfetti: true) {
                        model.showsProfile = true
                        dismiss()
                    }
                    .transition(.opacity)
                } else if started {
                    card(cards[index], isLast: index == cards.count - 1)
                        .id(index)
                        .transition(Motion.pageTransition(forward: true, reduceMotion: reduceMotion))
                } else {
                    intro
                        .transition(Motion.pageTransition(forward: true, reduceMotion: reduceMotion))
                }
            }
            .frame(maxHeight: .infinity)
            .clipped()
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.screen, value: index)
        .animation(Motion.screen, value: started)
        .animation(Motion.screen, value: finished)
        .sensoryFeedback(.impact(weight: .medium), trigger: pledges)
        .sensoryFeedback(.success, trigger: finished)
    }

    private var intro: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    Mascot(pose: .reading, size: Theme.Size.courseHeroArt)
                    Text("Dog parent commitment")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Five short promises to \(model.dog.name). Say \"I do\" to each, and the training passport is yours.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.top, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            PrimaryButton(title: "Start", showsChevron: true) { started = true }
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
    }

    private func card(_ pledge: LessonPage, isLast: Bool) -> some View {
        VStack(spacing: Theme.Spacing.lg) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    if let pose = pledge.pose {
                        Mascot(pose: pose, size: Theme.Size.stepArt)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.Size.pledgeArt)
                            .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("I promise to")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                        Text(pledge.title)
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(pledge.text)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink.opacity(0.85))
                            .lineSpacing(3)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, Theme.Spacing.md)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            Group {
                if isLast {
                    Button(action: takePledge) {
                        Label("I do", systemImage: "heart.fill")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.onAccent)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                            .background(Theme.accent, in: .capsule)
                            .contentShape(.capsule)
                    }
                    .buttonStyle(PrimaryPressStyle())
                } else {
                    PrimaryButton(title: "I do", fill: Theme.surface, ink: Theme.ink, action: takePledge)
                }
            }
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
