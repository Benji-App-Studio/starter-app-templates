import SwiftUI

/// The words and fields of one step, between the nest and the buttons.
struct OnboardingPage: View {
    /// The step it was made for; it keeps it while it leaves.
    @State private var step: OnboardingStep
    /// The words wait while a large nest above them gets small.
    @State private var wait: Double
    private let draft: OnboardingDraft
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    init(draft: OnboardingDraft) {
        self.draft = draft
        _step = State(initialValue: draft.step)
        _wait = State(initialValue: draft.nestShrinks ? Motion.Length.nestShrinks : 0)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.sm) {
                    Text(title)
                        .font(step == .welcome && !typeSize.isAccessibilitySize ? Theme.Typeface.name : Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                        .comesIn(0, wait: wait)
                    if let line {
                        Text(line)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                            .lineSpacing(2)
                            .comesIn(1, wait: wait)
                    }
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                content.comesIn(2, wait: wait)
            }
            .frame(maxWidth: Theme.Size.reading)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
    }

    @ViewBuilder
    private var content: some View {
        @Bindable var model = model
        switch step {
        case .welcome, .arrival, .postpartum: EmptyView()
        case .aboutYou: AboutYouStep()
        case .baby: BabyStep(draft: draft)
        case .babyActivities: ActivitySwitches(activities: TrackedActivity.baby, picks: $model.activities)
        case .parentActivities: ActivitySwitches(activities: TrackedActivity.parent, picks: $model.activities)
        case .notifications: NotificationsStep(babyName: draft.babies.first?.trimmedName ?? "")
        case .letter: WelcomeNote()
        }
    }

    private var name: String { model.parentName.trimmingCharacters(in: .whitespaces) }

    private var title: String {
        switch step {
        case .welcome: AppConfig.name
        case .arrival: "Is your baby here yet?"
        case .aboutYou: "A little about you"
        case .baby: draft.babies.count > 1 ? "Tell us about your babies" : "Tell us about your baby"
        case .babyActivities: "What do you want to track?"
        case .postpartum: "And how are you?"
        case .parentActivities: "What helps you?"
        case .notifications: "A nudge when you need it"
        case .letter: name.isEmpty ? "Welcome to the nest" : "Welcome to the nest, \(name)"
        }
    }

    private var line: String? {
        switch step {
        case .welcome: "Feeds, sleep and diapers, woven into one calm day."
        case .arrival: "It changes what you see first. You can switch later with one tap."
        case .aboutYou: "Your name is on your own page. Nothing leaves this iPhone."
        case .baby: draft.isBorn ? nil : "A nickname is fine, or add a name later."
        case .babyActivities: "Switch off what you don't need. You can change it any time."
        case .postpartum: "You can keep track of your own recovery, sleep and mood on a page only you see."
        case .parentActivities: "These are on your own page, apart from your baby's."
        case .notifications: "We tell you when a timer is still running or the next feed is near."
        case .letter: nil
        }
    }
}
