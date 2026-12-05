import SwiftUI

/// A single-choice question. Picking an option saves it and moves on.
struct ChoiceStep: View {
    @Environment(AppModel.self) private var model
    let id: String
    let title: String
    let message: String
    let options: [OnboardingOption]
    let next: () -> Void
    @State private var advancing = false

    var body: some View {
        OnboardingPage(title: title, message: message) {
            EmptyView()
        } content: {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(options) { option in
                    OptionRow(option: option, isSelected: model.answer(id) == option.id) {
                        pick(option.id)
                    }
                }
            }
        }
    }

    private func pick(_ option: String) {
        guard !advancing else { return }
        advancing = true
        model.answers[id] = option
        Task {
            try? await Task.sleep(for: .milliseconds(280))
            next()
        }
    }
}
