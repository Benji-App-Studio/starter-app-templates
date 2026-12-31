import SwiftUI

/// Three statements on cards: right for yes, left for no, with a stamp. Each yes sets up the app.
struct HabitsStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let flow: OnboardingFlow
    @State private var number = 0
    @State private var leaving: Leaving?
    @GestureState(resetTransaction: Transaction(animation: Motion.settle)) private var drag = CGSize.zero

    private struct Leaving {
        let question: HabitQuestion
        let isYes: Bool
        var offset: CGSize
    }

    private let questions = OnboardingConfig.habits
    private static let throwDistance: CGFloat = 90

    var body: some View {
        OnboardingPage(title: "Is this you?") {
            VStack(spacing: Theme.Spacing.xl) {
                ZStack {
                    ForEach(Array(questions.enumerated().reversed()), id: \.element.id) { index, question in
                        if index >= number {
                            let place = index - number
                            HabitCard(question: question, stamp: place == 0 && drag != .zero ? drag.width > 0 : nil,
                                      strength: min(1, abs(drag.width) / Self.throwDistance))
                                .rotationEffect(.degrees(StudyStack.angle(at: place) + (place == 0 ? StudyStack.angle(dragged: drag.width) : 0)))
                                .offset(StudyStack.offset(at: place))
                                .offset(x: place == 0 ? drag.width : 0, y: place == 0 ? drag.height * 0.3 : 0)
                                .allowsHitTesting(place == 0)
                                .accessibilityHidden(place != 0)
                                .transition(.identity)
                        }
                    }
                    if let leaving {
                        HabitCard(question: leaving.question, stamp: leaving.isYes, strength: 1)
                            .rotationEffect(.degrees(StudyStack.angle(dragged: leaving.offset.width)))
                            .offset(leaving.offset)
                            .accessibilityHidden(true)
                            .transition(.identity)
                    }
                }
                .frame(height: 310)
                .gesture(swipe)
                let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
                    : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
                layout {
                    button("Not me", symbol: "xmark", isYes: false)
                    button("That's me", symbol: "checkmark", isYes: true)
                }
            }
        }
        .haptic(.impact(weight: .light), trigger: number)
    }

    private func button(_ title: String, symbol: String, isYes: Bool) -> some View {
        Button {
            answer(isYes, from: .zero)
        } label: {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.headline)
                .foregroundStyle(isYes ? Theme.onAccent : Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                .background(isYes ? Theme.accent : Theme.field, in: .rect(cornerRadius: Theme.Radius.control))
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(leaving != nil || number >= questions.count)
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 10)
            .updating($drag) { value, state, _ in state = value.translation }
            .onEnded { value in
                guard abs(value.translation.width) > Self.throwDistance || abs(value.predictedEndTranslation.width) > Self.throwDistance * 2.4 else { return }
                answer(value.translation.width > 0, from: CGSize(width: value.translation.width, height: value.translation.height * 0.3))
            }
    }

    private func answer(_ isYes: Bool, from start: CGSize) {
        guard leaving == nil, number < questions.count else { return }
        let question = questions[number]
        flow.habits[question.id] = isYes
        leaving = Leaving(question: question, isYes: isYes, offset: start)
        withAnimation(Motion.reduced(Motion.moveUp, reduceMotion: reduceMotion)) { number += 1 }
        Task {
            // The stamp is read before a card answered with a button goes.
            try? await Task.sleep(for: start == .zero ? Motion.stampHolds : Motion.frame)
            withAnimation(Motion.reduced(Motion.toPile, reduceMotion: reduceMotion)) {
                leaving?.offset = CGSize(width: isYes ? 520 : -520, height: start.height + 30)
            } completion: {
                leaving = nil
            }
            guard number == questions.count else { return }
            // The page goes while the last card is still on its way, so it is never seen empty.
            try? await Task.sleep(for: Motion.afterLastCard)
            flow.next()
        }
    }
}
