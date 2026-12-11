import SwiftData
import SwiftUI

/// The breath test again, from Progress. Saves a new score.
struct BreathTestSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var stage: TestStage = .intro
    @State private var seconds: Double?
    @State private var confetti = 0

    var body: some View {
        ZStack {
            DuskBackground()
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button("Close") { dismiss() }
                        .font(Theme.Typeface.headline)
                        .frame(minHeight: Theme.Size.tap)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                ScrollView {
                    Group {
                        if let seconds {
                            ScoreStep(seconds: seconds) {
                                self.seconds = nil
                                stage = .inhale
                            }
                        } else {
                            BreathTestPanel(stage: $stage) { result in
                                seconds = result
                                stage = .intro
                                confetti += 1
                            }
                        }
                    }
                    .padding(Theme.Spacing.gutter)
                    .transition(.opacity)
                }
                .scrollBounceBehavior(.basedOnSize)
                .defaultScrollAnchor(.center)
                PrimaryButton(title: buttonTitle, look: .dusk, isEnabled: seconds != nil || stage == .intro) {
                    if let seconds {
                        context.insert(BreathTest(date: .now, seconds: seconds))
                        try? context.save()
                        dismiss()
                    } else {
                        stage = .inhale
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
            }
            .foregroundStyle(Theme.Dusk.ink)
            Confetti(trigger: confetti).ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
        .sensoryFeedback(.success, trigger: confetti)
        .animation(Motion.step, value: stage)
        .animation(Motion.step, value: seconds)
    }

    private var buttonTitle: String {
        if seconds != nil { return "Save score" }
        switch stage {
        case .intro: return "Start the test"
        case .inhale: return "Breathing in"
        case .ready, .timing: return "Hold the circle above"
        }
    }
}
