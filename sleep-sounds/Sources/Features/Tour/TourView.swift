import SwiftUI

/// After the paywall: Dozy's scripted welcome as a chat, a choice of where to start, then
/// "How did you hear about us?". Nothing here talks to a server; the answer stays on the device.
struct TourView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var messages: [ChatMessage] = []
    @State private var choice: TourChoice?
    @State private var asksSource = false

    var body: some View {
        ZStack {
            NightBackdrop()
            if asksSource {
                source
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else {
                chat
            }
        }
        .skyHeaderFade()
        .animation(Motion.step, value: asksSource)
        .task { await say(greeting) }
    }

    // MARK: Chat

    private var chat: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(messages) { message in
                    ChatBubble(message: message)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .animation(Motion.step, value: messages)
        }
        .defaultScrollAnchor(.bottom)
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                switch choice {
                case .intro:
                    TourButton(title: "Yes, please", isPrimary: true) { showOverview(after: "Yes, please") }
                    TourButton(title: "Take me to the app") { pick("Take me to the app", tab: .home) }
                case .explore:
                    TourButton(title: "Sounds", isPrimary: true) { pick("Sounds", tab: .sounds) }
                    TourButton(title: "Mixes for tonight") { pick("Mixes for tonight", tab: .home) }
                    TourButton(title: "Sleep timer") { pick("Sleep timer", tab: .sleep) }
                case nil:
                    EmptyView()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .skyFooterFade()
            .animation(Motion.step, value: choice)
        }
    }

    private var greeting: [String] {
        (model.entitled ? [PaywallConfig.allSet] : []) + OnboardingConfig.tourGreeting
    }

    private func showOverview(after title: String) {
        choice = nil
        messages.append(ChatMessage(text: title, isFromPerson: true))
        Task {
            await say(OnboardingConfig.tourOverview + [OnboardingConfig.tourQuestion], ending: .explore)
        }
    }

    private func pick(_ title: String, tab: AppTab) {
        choice = nil
        messages.append(ChatMessage(text: title, isFromPerson: true))
        model.tab = tab
        Task {
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 0 : 500))
            asksSource = true
        }
    }

    /// Dozy's lines arrive one at a time, then the choices appear.
    private func say(_ lines: [String], ending: TourChoice = .intro) async {
        for line in lines {
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 50 : 700))
            messages.append(ChatMessage(text: line, isFromPerson: false))
        }
        choice = ending
    }

    // MARK: Source question

    private var source: some View {
        let question = OnboardingConfig.source
        return ScrollView {
            VStack(spacing: Theme.Spacing.section) {
                Text("Lastly, how did you hear about us?")
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(Theme.onSky)
                    .multilineTextAlignment(.center)
                    .padding(.top, Theme.Spacing.lg)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(question.options) { option in
                        AnswerCard(option: option, isSelected: model.answer(question.id) == option.id) {
                            model.answers[question.id] = option.id
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                PrimaryButton(title: "Continue", isEnabled: model.answer(question.id) != nil) { model.tourDone = true }
                Button("Skip") { model.tourDone = true }
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.onSkySecondary)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                    .buttonStyle(PressStyle())
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .skyFooterFade()
        }
    }
}
