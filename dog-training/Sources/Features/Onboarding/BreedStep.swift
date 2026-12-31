import SwiftUI

/// "What breed is your dog?": a large field on a rule over breed pills; typing filters them. What is typed counts as the
/// answer at once, also when it is not in the list. "I don't know my dog's breed yet" answers Mixed breed and moves on.
struct BreedStep: View {
    let title: String
    let subtitle: String?
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var query = ""
    @State private var selection: String?
    @State private var picks = 0
    @FocusState private var searching: Bool

    private var trimmed: String { query.trimmingCharacters(in: .whitespaces) }

    private var shown: [String] {
        let all = OnboardingConfig.breeds
        guard !trimmed.isEmpty else { return all }
        let matches = all.filter { $0.localizedCaseInsensitiveContains(trimmed) }
        guard let typed, !matches.contains(typed) else { return matches }
        return matches + [typed]
    }

    /// The breed in the field, spelled as in the list when it is there.
    private var typed: String? {
        guard !trimmed.isEmpty else { return nil }
        return OnboardingConfig.breeds.first { $0.caseInsensitiveCompare(trimmed) == .orderedSame }
            ?? trimmed.prefix(1).uppercased() + trimmed.dropFirst()
    }

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle, isReady: selection != nil, link: searching && !trimmed.isEmpty ? nil : "I don't know my dog's breed yet", onLink: {
            choose(OnboardingConfig.breeds[0])
            onNext()
        }, onNext: onNext) {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                UnderlineField(placeholder: "Dog breed", text: $query, isFocused: searching)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .focused($searching)
                    .submitLabel(.done)
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(shown, id: \.self) { breed in
                        Chip(title: breed, isSelected: selection == breed) { choose(breed) }
                            .transition(WordSwap())
                    }
                }
                .motion(Motion.unfold, value: shown)
            }
        }
        .onAppear {
            selection = model.answer(DogProfile.Key.breed)
            query = selection ?? ""
        }
        .onChange(of: query) {
            guard typed != selection else { return }
            selection = typed
            model.setAnswer(typed, for: DogProfile.Key.breed)
        }
        .sensoryFeedback(.selection, trigger: picks)
    }

    private func choose(_ breed: String) {
        selection = breed
        query = breed
        picks += 1
        model.setAnswer(breed, for: DogProfile.Key.breed)
        searching = false
    }
}
