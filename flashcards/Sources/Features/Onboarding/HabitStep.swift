import SwiftUI

struct HabitStep: View {
    @Environment(AppModel.self) private var model
    let question: HabitQuestion
    let number: Int
    let next: () -> Void
    @State private var advancing = false

    var body: some View {
        OnboardingPage(title: question.text, message: "Question \(number + 1) of \(OnboardingConfig.habits.count)") {
            EmptyView()
        } content: {
            HStack(spacing: Theme.Spacing.sm) {
                answer("No", symbol: "hand.thumbsdown", id: "no")
                answer("Yes", symbol: "hand.thumbsup", id: "yes")
            }
        }
    }

    private func answer(_ title: String, symbol: String, id: String) -> some View {
        let isSelected = model.answer(question.id) == id
        return Button {
            guard !advancing else { return }
            advancing = true
            model.answers[question.id] = id
            Task {
                try? await Task.sleep(for: .milliseconds(280))
                next()
            }
        } label: {
            VStack(spacing: Theme.Spacing.xs) {
                Image(systemName: symbol).font(.title.weight(.semibold))
                Text(title).font(Theme.Typeface.headline)
            }
            .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
            .frame(maxWidth: .infinity, minHeight: 120)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .haptic(.selection, trigger: isSelected) { _, new in new }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
