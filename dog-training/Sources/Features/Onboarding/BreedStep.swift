import SwiftUI

/// "What breed is your dog?": a large field on a rule over breed pills; typing filters them. Typing a breed that is not listed
/// offers it as its own pill. "I don't know my dog's breed yet" answers Mixed breed and moves on.
struct BreedStep: View {
    let title: String
    let subtitle: String?
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var query = ""
    @State private var selection: String?
    @FocusState private var searching: Bool

    private var trimmed: String { query.trimmingCharacters(in: .whitespaces) }

    private var shown: [String] {
        let all = OnboardingConfig.breeds
        guard !trimmed.isEmpty else { return all }
        let matches = all.filter { $0.localizedCaseInsensitiveContains(trimmed) }
        let exact = all.contains { $0.caseInsensitiveCompare(trimmed) == .orderedSame }
        return exact ? matches : matches + [trimmed.capitalized]
    }

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle) {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                UnderlineField(placeholder: "Dog breed", text: $query, isFocused: searching)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .focused($searching)
                    .submitLabel(.done)
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(shown, id: \.self) { breed in
                        Chip(title: breed, isSelected: selection == breed) { choose(breed) }
                    }
                }
                .animation(Motion.quick, value: shown)
            }
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: selection != nil, showsChevron: true, action: onNext)
            LinkButton(title: "I don't know my dog's breed yet") {
                choose(OnboardingConfig.breeds[0])
                onNext()
            }
        }
        .onAppear {
            selection = model.answer(DogProfile.Key.breed)
            query = selection ?? ""
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func choose(_ breed: String) {
        selection = breed
        query = breed
        model.setAnswer(breed, for: DogProfile.Key.breed)
        searching = false
    }
}
