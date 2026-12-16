import SwiftUI

/// The quiz's one sheet. It walks through the questions itself, sliding to the next once an answer
/// is picked; opened for a single question from the summary, it closes after that one.
struct QuizSheet: View {
    @Binding var answers: GoalAnswers
    @Binding var weightUnit: WeightUnit
    let start: QuizStep
    let singleStep: Bool
    let hapticsOn: Bool
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: QuizStep
    @State private var weight: Int
    @State private var picks = 0
    @State private var advancing = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(answers: Binding<GoalAnswers>, weightUnit: Binding<WeightUnit>, start: QuizStep, singleStep: Bool,
         hapticsOn: Bool, onFinish: @escaping () -> Void) {
        _answers = answers
        _weightUnit = weightUnit
        self.start = start
        self.singleStep = singleStep
        self.hapticsOn = hapticsOn
        self.onFinish = onFinish
        _step = State(initialValue: start)
        _weight = State(initialValue: answers.wrappedValue.weightKg ?? GoalMath.defaultWeightKg)
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ScrollView {
                Group {
                    switch step {
                    case .sex:
                        options(Sex.allCases, selected: answers.sex) { answers.sex = $0 }
                    case .weight:
                        weightPicker
                    case .activity:
                        options(Activity.allCases, selected: answers.activity) { answers.activity = $0 }
                    case .weather:
                        options(Weather.allCases, selected: answers.weather) { answers.weather = $0 }
                    }
                }
                .id(step)
                .transition(reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                                                   removal: .move(edge: .leading).combined(with: .opacity)))
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            Text("Your answers stay on this phone")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Size.closeButton + Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.sm)
        .overlay(alignment: .topTrailing) {
            CloseButton(action: onFinish)
                .padding(.trailing, Theme.Spacing.xs)
                .padding(.top, Theme.Spacing.xs)
        }
        .background(Theme.background)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(step.title)
        .presentationDetents(dynamicTypeSize.isAccessibilitySize ? [.large] : [.height(detentHeight), .large])
        .presentationCornerRadius(Theme.Radius.sheet)
        .interactiveDismissDisabled(!singleStep)
        .haptic(.selection, trigger: picks, enabled: hapticsOn)
    }

    private func options<Option: CaseIterable & Identifiable & Equatable>(
        _ all: [Option], selected: Option?, pick: @escaping (Option) -> Void
    ) -> some View where Option: QuizChoice {
        VStack(spacing: Theme.Spacing.xs) {
            ForEach(all) { option in
                QuizOption(title: option.title, symbol: option.symbol, isSelected: option == selected) {
                    pick(option)
                    picks += 1
                    advance()
                }
            }
        }
    }

    /// Each sheet is as tall as its rows, so the quiz page shows above it.
    private var detentHeight: CGFloat {
        switch step {
        case .sex: 470
        case .weight: 400
        case .activity: 340
        case .weather: 400
        }
    }

    /// A two-column wheel: the number, then kg or lbs.
    private var weightPicker: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack(spacing: 0) {
                Picker("Weight", selection: $weight) {
                    ForEach(Array(GoalMath.weightRangeKg), id: \.self) { kg in
                        Text(weightUnit == .kg ? "\(kg)" : "\(GoalMath.lbs(fromKg: kg))")
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.accentInk)
                            .tag(kg)
                    }
                }
                .frame(width: Theme.Size.wheelColumn)
                .clipped()
                .contentShape(.rect)
                Picker("Unit", selection: $weightUnit) {
                    ForEach(WeightUnit.allCases) { unit in
                        Text(unit.rawValue)
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.accentInk)
                            .tag(unit)
                    }
                }
                .frame(width: Theme.Size.wheelColumn)
                .clipped()
                .contentShape(.rect)
            }
            .pickerStyle(.wheel)
            .frame(height: 190)
            PillButton(title: "DONE") {
                answers.weightKg = weight
                picks += 1
                advance()
            }
            .frame(minWidth: Theme.Size.pillWidth * 0.6)
        }
        .frame(maxWidth: .infinity)
    }

    private func advance() {
        guard !advancing else { return }
        advancing = true
        Task {
            defer { advancing = false }
            try? await Task.sleep(for: Motion.addLinger)
            if singleStep || step.next == nil {
                onFinish()
            } else if let next = step.next {
                withAnimation(Motion.step) { step = next }
            }
        }
    }
}
