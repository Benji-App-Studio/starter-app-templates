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
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            HStack {
                Text(step.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if !singleStep {
                    Text("\(step.rawValue + 1)/\(QuizStep.allCases.count)")
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                }
            }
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
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.background)
        .presentationDetents(dynamicTypeSize.isAccessibilitySize ? [.large] : [.height(step == .weight ? 440 : step == .sex ? 520 : 420), .large])
        .presentationCornerRadius(Theme.Radius.sheet)
        .presentationDragIndicator(.visible)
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

    private var weightPicker: some View {
        VStack(spacing: Theme.Spacing.md) {
            Picker("Unit", selection: $weightUnit) {
                ForEach(WeightUnit.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            Picker("Weight", selection: $weight) {
                ForEach(Array(GoalMath.weightRangeKg), id: \.self) { kg in
                    Text(weightUnit == .kg ? "\(kg) kg" : "\(GoalMath.lbs(fromKg: kg)) lbs").tag(kg)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 170)
            PillButton(title: "DONE", expands: true) {
                answers.weightKg = weight
                picks += 1
                advance()
            }
        }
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
