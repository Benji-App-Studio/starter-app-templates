import SwiftUI

/// A question with one answer. Picking it saves it and lifts the page off.
struct ChoiceStep: View {
    @Environment(AppModel.self) private var model
    let id: String
    let title: String
    let options: [OnboardingOption]
    let next: () -> Void
    @State private var isLeaving = false

    var body: some View {
        OnboardingPage(title: title) {
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(options) { option in
                    OptionRow(option: option, isSelected: model.answer(id) == option.id) { pick(option.id) }
                }
            }
        }
    }

    private func pick(_ option: String) {
        guard !isLeaving else { return }
        isLeaving = true
        model.answers[id] = option
        Task {
            try? await Task.sleep(for: Motion.beforeNextPage)
            next()
            isLeaving = false
        }
    }
}
