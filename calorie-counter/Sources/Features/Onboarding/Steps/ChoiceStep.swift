import SwiftUI

/// Every question with options: stacked cards, yes/no halves, pills, or multi-select with checkboxes.
/// Single-select layouts advance on tap after a beat, so the person sees their choice land.
struct ChoiceStep: View {
    let context: QuizContext
    let question: QuizQuestion
    @State private var picked: Set<String> = []
    @State private var advancing = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var section: QuizSection { context.step.section ?? .profile }
    private var options: [QuizOption] { question.options(context.values) }

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress) {
            if question.id == "goal" {
                greeting
            } else {
                if let art = question.art {
                    Art(art, height: question.layout == .yesNo ? 120 : 150)
                        .frame(maxWidth: .infinity, alignment: question.layout == .yesNo ? .leading : .center)
                }
                QuizHeading(lead: question.lead(context.values), title: question.title(context.values))
            }
            optionsView
        } bar: {
            if question.layout == .multi {
                // Next only appears once something is picked, as in a checklist that's ready to submit.
                BottomActionBar(title: picked.isEmpty ? nil : "Next", onBack: context.back) {
                    context.answers.wrappedValue.setSelections(question.id, picked)
                    context.next()
                }
                .animation(Motion.quick, value: picked.isEmpty)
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
            if typeSize.isAccessibilitySize {
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(options) { option in pill(option) }
                }
            } else {
                // One row that runs off the edge and scrolls, so every answer reads as equal.
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(options) { option in pill(option) }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
                .padding(.horizontal, -Theme.Spacing.gutter)
                .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
            }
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
            .frame(minHeight: Theme.Size.pill)
            .background(isOn ? section.selected : Theme.card, in: .rect(cornerRadius: Theme.Radius.tile))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.tile).strokeBorder(isOn ? section.color : .clear, lineWidth: 2))
            .frame(minHeight: Theme.Size.target)
            .contentShape(.rect)
            .buttonStyle(PressStyle())
            .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// "Hello Sam!" with Berry in a soft circle, all centred, before the first real question.
    private var greeting: some View {
        VStack(spacing: Theme.Spacing.md) {
            Art("berry-wave", height: 110)
                .frame(width: 150, height: 150)
                .background(Theme.card, in: .circle)
            Text(question.lead(context.values) ?? "")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
            Text(question.title(context.values))
                .font(Theme.Typeface.lead)
                .foregroundStyle(Theme.body)
                .accessibilityAddTraits(.isHeader)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.bottom, Theme.Spacing.xs)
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
