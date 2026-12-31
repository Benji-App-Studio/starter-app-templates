import SwiftData
import SwiftUI

/// The buttons of onboarding. The large one keeps its place on every step; a second answer slides in
/// under it where a question has two.
struct OnboardingFooter: View {
    let draft: OnboardingDraft
    let next: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @State private var isAsking = false

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            PrimaryButton(title: title, isLoading: isAsking, isEnabled: isEnabled, action: primary)
            if let second {
                SecondaryButton(title: second, action: secondary)
                    .disabled(isAsking)
                    // Covers the small print it passes on its way in.
                    .background(Theme.background, in: .capsule)
                    .zIndex(1)
                    .transition(Drawer(beyond: 60))
            }
            if draft.step == .welcome {
                Text("Everything you log stays on this iPhone.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .transition(WordSwap())
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.sm)
        .frame(maxWidth: Theme.Size.reading)
        .frame(maxWidth: .infinity)
        .background(Theme.background, ignoresSafeAreaEdges: .bottom)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var title: String {
        switch draft.step {
        case .welcome: "Get started"
        case .arrival: "My baby is here"
        case .postpartum: "Yes, for me too"
        case .notifications: "Turn on notifications"
        case .letter: "Open the nest"
        default: "Next"
        }
    }

    private var second: String? {
        switch draft.step {
        case .arrival: "We're expecting"
        case .postpartum: "Not for me"
        case .notifications: "Not now"
        default: nil
        }
    }

    private var isEnabled: Bool {
        switch draft.step {
        case .aboutYou: !model.parentName.trimmingCharacters(in: .whitespaces).isEmpty
        case .baby: draft.babiesValid
        case .babyActivities: TrackedActivity.baby.contains(where: model.isOn)
        case .parentActivities: TrackedActivity.parent.contains(where: model.isOn)
        default: true
        }
    }

    private func primary() {
        switch draft.step {
        case .arrival:
            draft.setArrival(true)
            next()
        case .postpartum:
            model.tracksPostpartum = true
            next()
        case .notifications:
            isAsking = true
            Task {
                await Notifications.requestPermission()
                isAsking = false
                next()
            }
        case .letter:
            draft.finish(model: model, context: context)
        default:
            next()
        }
    }

    private func secondary() {
        if draft.step == .arrival { draft.setArrival(false) }
        if draft.step == .postpartum { model.tracksPostpartum = false }
        next()
    }
}
