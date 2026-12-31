import SwiftUI

/// The button under the stack. It stays where it is and changes its words with the page. Questions that
/// go on by themselves show a hint in its place.
struct OnboardingFooter: View {
    @Environment(AppModel.self) private var model
    let flow: OnboardingFlow
    @State private var isAsking = false

    var body: some View {
        ZStack {
            if let title {
                PrimaryButton(title: title, look: .paper, isLoading: isAsking, isEnabled: isEnabled, action: act)
                    .transition(.opacity.animation(Motion.fade))
            } else if let hint {
                Text(hint)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .transition(.opacity.animation(Motion.fade))
            }
        }
        .frame(minHeight: Theme.Size.primaryButton)
        .padding(.bottom, Theme.Spacing.xs)
    }

    private var title: String? {
        switch flow.step {
        case .welcome: "Get started"
        case .goal, .language, .level, .habits, .packing: nil
        case .firstCard: flow.cardIsMade ? "Continue" : "Make the card"
        case .boxes: flow.pickedDecks.isEmpty ? "Go on without a box" : flow.pickedDecks.count == 1 ? "Take this box" : "Take \(flow.pickedDecks.count) boxes"
        case .reminder: "Remind me"
        case .pace, .curve, .science, .privacy: "Continue"
        }
    }

    private var hint: String? {
        switch flow.step {
        case .goal, .language, .level: "Tap one to go on"
        case .habits: "Right if it is you, left if it is not"
        default: nil
        }
    }

    private var isEnabled: Bool { flow.step != .firstCard || flow.canMakeCard }

    private func act() {
        switch flow.step {
        case .firstCard where !flow.cardIsMade: flow.cardIsMade = true
        case .reminder: ask()
        default: flow.next()
        }
    }

    private func ask() {
        isAsking = true
        Task {
            model.remindersOn = await Reminders.requestPermission()
            isAsking = false
            flow.next()
        }
    }
}
