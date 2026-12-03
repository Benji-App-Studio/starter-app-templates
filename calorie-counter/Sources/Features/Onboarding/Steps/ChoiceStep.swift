import SwiftUI

/// Every question with options: stacked cards, yes/no halves, pills, or multi-select with checkboxes.
/// Single-select layouts advance on tap after a beat, so the person sees their choice land.
struct ChoiceStep: View {
    let context: QuizContext
    let question: QuizQuestion
    @State private var picked: Set<String> = []
    @State private var advancing = false

    private var section: QuizSection { context.step.section ?? .profile }
    private var options: [QuizOption] { question.options(context.values) }

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress) {
            if let art = question.art {
                Art(art, height: 150)
                    .frame(maxWidth: .infinity)
            }
            QuizHeading(lead: question.lead(context.values), title: question.title(context.values),
                        serifLead: question.id == "goal")
            optionsView
        } bar: {
            if question.layout == .multi {
                BottomActionBar(title: "Next", isEnabled: !picked.isEmpty, onBack: context.back) {
                    context.answers.wrappedValue.setSelections(question.id, picked)
                    context.next()
                }
            } else {
                BottomActionBar(onBack: context.back)
            }
        }
        .onAppear {
            picked = question.layout == .multi
                ? context.values.selections(question.id)
                : Set([context.values[question.id]].compactMap { $0 })
        }
        .sensoryFeedback(.selection, trigger: picked)
    }

    @ViewBuilder private var optionsView: some View {
        switch question.layout {
        case .yesNo:
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(options) { option in
                    OptionCard(label: option.label, isSelected: picked.contains(option.id), section: section, centered: true) {
                        choose(option)
                    }
                }
            }
        case .pills:
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(options) { option in
                        pill(option)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
        case .list, .multi:
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(options) { option in
                    OptionCard(label: option.label, isSelected: picked.contains(option.id), section: section,
                               showsCheckbox: question.layout == .multi) {
                        question.layout == .multi ? toggle(option) : choose(option)
                    }
                }
            }
        }
    }

    private func pill(_ option: QuizOption) -> some View {
        let isOn = picked.contains(option.id)
        return Button(option.label) { choose(option) }
            .font(isOn ? Theme.Typeface.bodyBold : Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(minHeight: Theme.Size.option)
            .background(isOn ? section.selected : Theme.card, in: .capsule)
            .overlay(Capsule().strokeBorder(isOn ? section.color : .clear, lineWidth: 2))
            .buttonStyle(PressStyle())
            .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func toggle(_ option: QuizOption) {
        if picked.contains(option.id) {
            picked.remove(option.id)
        } else if option.id == question.exclusive {
            picked = [option.id]
        } else {
            picked.insert(option.id)
            if let exclusive = question.exclusive { picked.remove(exclusive) }
        }
    }

    private func choose(_ option: QuizOption) {
        guard !advancing else { return }
        advancing = true
        picked = [option.id]
        context.answers.wrappedValue[question.id] = option.id
        Task {
            try? await Task.sleep(for: .milliseconds(220))
            context.next()
            advancing = false
        }
    }
}
