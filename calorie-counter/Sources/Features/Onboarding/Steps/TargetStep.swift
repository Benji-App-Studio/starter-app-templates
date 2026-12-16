import SwiftUI

/// The target weight, then (stacked under it) the pace: slowly, in the middle, or as fast as possible.
struct TargetStep: View {
    let context: QuizContext
    @State private var target = ""
    @State private var showsPace = false
    @State private var pace = 1.0
    @FocusState private var focus: Bool

    private var section: QuizSection { context.step.section ?? .profile }
    private var answers: QuizAnswers { context.values }

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress, anchorsToBottom: true) {
            QuizHeading(lead: answers.goal.targetLead,
                        title: answers.goal == .muscle ? "What weight would you like to reach?" : "What would be your ideal weight?",
                        serifLead: true)
            MeasureField(label: "Target weight", text: $target, unit: answers.imperial ? "lb" : "kg",
                         isAnswered: showsPace, section: section, focus: $focus)
                .padding(.top, -Theme.Spacing.md)
            if let message = validation, !target.isEmpty {
                Text(message)
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.over)
            }
            if showsPace {
                QuizHeading(title: "What pace do you want to reach your goal at?")
                    .padding(.top, Theme.Spacing.lg)
                    .transition(.opacity)
                PaceSlider(value: $pace, tint: section.color)
                    .transition(.opacity)
            }
        } bar: {
            BottomActionBar(title: "Next", isEnabled: targetKg != nil && validation == nil, onBack: back, onPrimary: next,
                            docked: focus)
        }
        .animation(Motion.step, value: showsPace)
        .onAppear {
            if let kg = answers.targetKg {
                target = answers.imperial ? String(Int((kg * Units.poundsPerKilo).rounded())) : kg.formatted(.number.precision(.fractionLength(0...1)))
            }
            pace = Double(answers.pace)
            focus = true
        }
    }

    private var targetKg: Double? {
        guard let raw = Double(target.replacingOccurrences(of: ",", with: ".")) else { return nil }
        let kg = answers.imperial ? raw / Units.poundsPerKilo : raw
        return (30...300).contains(kg) ? kg : nil
    }

    private var validation: String? {
        guard let kg = targetKg, let current = answers.weightKg else { return nil }
        switch answers.goal {
        case .lose where kg >= current: return "Pick a weight below your current \(answers.weightText(current))."
        case .muscle where kg <= current: return "Pick a weight above your current \(answers.weightText(current))."
        default: return nil
        }
    }

    private func next() {
        if !showsPace {
            showsPace = true
            focus = false
            return
        }
        guard let kg = targetKg else { return }
        var updated = answers
        updated["target"] = String(kg)
        updated["pace"] = String(Int(pace))
        context.answers.wrappedValue = updated
        context.next()
    }

    private func back() {
        if showsPace { showsPace = false } else { context.back?() }
    }
}
