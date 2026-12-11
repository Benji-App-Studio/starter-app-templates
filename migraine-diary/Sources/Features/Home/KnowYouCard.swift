import SwiftUI

/// Two quick questions, one at a time. Once both are answered it shows them, with a way to change.
struct KnowYouCard: View {
    @Environment(AppModel.self) private var model
    @State private var editing = false

    private var next: HomeQuestion? {
        editing ? HomeQuestion.all.first : HomeQuestion.all.first { model.answers[$0.id] == nil }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("To know you better")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            if let question = next {
                Text(question.text)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .id(question.id)
                    .transition(.opacity)
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(question.options, id: \.self) { option in
                        ChoiceChip(title: option, isSelected: model.answers[question.id] == option) {
                            answer(question, option)
                        }
                    }
                }
                Text("Your answer stays on this phone.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.faint)
            } else {
                ForEach(HomeQuestion.all) { question in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(question.text)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                        Text(model.answers[question.id] ?? "")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                    }
                }
                Button("Change answers") { editing = true }
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .frame(minHeight: Theme.Size.tapTarget)
            }
        }
        .card(padding: Theme.Spacing.lg)
        .motion(Motion.screen, value: next?.id)
        .sensoryFeedback(.selection, trigger: model.answers)
    }

    private func answer(_ question: HomeQuestion, _ option: String) {
        model.answers[question.id] = option
        if editing, question.id == HomeQuestion.all.last?.id {
            editing = false
        } else if editing, let index = HomeQuestion.all.firstIndex(where: { $0.id == question.id }) {
            let following = HomeQuestion.all[index + 1]
            model.answers[following.id] = nil
            editing = false
        }
    }
}
