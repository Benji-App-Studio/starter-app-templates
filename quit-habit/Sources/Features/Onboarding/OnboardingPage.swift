import SwiftUI

/// The page for one step. It gets the step as a value, so a page that leaves keeps its own content.
struct OnboardingPage: View {
    let step: OnboardingStep
    let flow: OnboardingFlow
    let finish: () -> Void

    var body: some View {
        @Bindable var flow = flow
        switch step {
        case .welcome:
            WelcomeStep(onContinue: advance)
        case .chatIntro:
            ChatStep(lines: [ChatLine(speaker: .nimbus, text: "Hi, I'm Nimbus! I'll be with you at **every step**, from today to your very last craving.")], art: .nimbusWave, onContinue: advance)
        case .chatProgram:
            ChatStep(lines: [ChatLine(speaker: .nimbus, text: "\(AppConfig.name) turns your answers into **a plan of your own**: a live counter, goals that fit your habits and a toolbox for every craving.")], art: .nimbusPoint, onContinue: advance)
        case .chatSteps:
            ChatStep(lines: [ChatLine(speaker: .nimbus, text: "We keep it simple: **small steps every day**, and every win counted. You'll see progress from the very first hour.")], art: .nimbusThink, onContinue: advance)
        case .chatDuo:
            ChatStep(lines: [
                ChatLine(speaker: .nimbus, text: "Ready to start your journey? Let's set up your plan first."),
                ChatLine(speaker: .pip, text: "**I'll help you with that!**"),
            ], art: .duoNotepad, onContinue: advance)
        case .name:
            NameStep(flow: flow, onContinue: advance)
        case .identity:
            SingleChoiceStep(question: "You identify yourself as:", options: Identity.allCases, title: \.title, selection: $flow.draft.identity, onContinue: advance)
        case .birthYear:
            NumberStep(question: "What is your year of birth?", placeholder: "1990", initial: flow.draft.birthYear, range: OnboardingFlow.birthYearRange()) { year in
                flow.enter(.birthYear) { $0.birthYear = year }
            }
        case .reason:
            SingleChoiceStep(question: "Which of the following is the main reason you want to change?", options: QuitReason.allCases, title: \.title, selection: $flow.draft.reason, onContinue: advance)
        case .fears:
            FearsStep(flow: flow, onContinue: advance)
        case .reassurance:
            ReassuranceStep(fears: flow.draft.fears, onContinue: advance)
        case .timing:
            TimingStep(flow: flow, onContinue: advance)
        case .quitDate:
            QuitDateStep(flow: flow, onContinue: advance)
        case .stayQuit:
            StayQuitStep(onContinue: advance)
        case .startedAge:
            SingleChoiceStep(question: "When did you start smoking?", options: flow.startedAges, title: \.title, selection: $flow.draft.startedAge, onContinue: advance)
        case .tries:
            SingleChoiceStep(question: "How many times have you tried to quit?", options: QuitTries.allCases, title: \.title, selection: $flow.draft.tries, onContinue: advance)
        case .lastChallenge:
            SingleChoiceStep(question: "What was the challenge to overcome last time?", options: LastChallenge.allCases, title: \.title, selection: $flow.draft.lastChallenge, onContinue: advance)
        case .circle:
            CircleValueStep(onContinue: advance)
        case .perDay:
            NumberStep(question: "How many cigarettes did you smoke per day?", placeholder: "10", initial: flow.entered.contains(.perDay) ? flow.draft.perDay : nil, range: UserProfile.perDayRange, quickPicks: [5, 10, 15, 20, 30]) { value in
                flow.enter(.perDay) { $0.perDay = value }
            }
        case .perPack:
            NumberStep(question: "How many cigarettes did a pack contain?", placeholder: "20", initial: flow.entered.contains(.perPack) ? flow.draft.perPack : nil, range: UserProfile.perPackRange, quickPicks: [10, 20, 25]) { value in
                flow.enter(.perPack) { $0.perPack = value }
            }
        case .packCost:
            PackCostStep(flow: flow)
        case .theme:
            ThemeStep(onContinue: advance)
        case .keepProgress:
            KeepProgressStep(name: flow.draft.displayName, onContinue: advance)
        case .yearValue:
            YearValueStep(profile: flow.draft, onContinue: advance)
        case .freshStart:
            OnboardingTrophyStep(trophy: .freshStart, onClose: advance)
        case .loader:
            LoaderStep(onDone: advance)
        case .paywall:
            PaywallView(onPurchased: advance, onClose: finish)
        case .winningTrial:
            OnboardingTrophyStep(trophy: .winningTrial, onClose: finish)
        }
    }

    private func advance() {
        flow.advance()
    }
}
