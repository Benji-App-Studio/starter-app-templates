import SwiftUI

/// "What breed is your dog?": a search field over breed pills. Typing a breed that is not listed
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
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Theme.muted)
                    TextField("Dog breed", text: $query)
                        .font(Theme.Typeface.body)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .focused($searching)
                        .submitLabel(.done)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.optionHeight)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.row)
                        .strokeBorder(searching ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
                }
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(shown, id: \.self) { breed in
                        Chip(title: breed, isSelected: selection == breed) { choose(breed) }
                    }
                }
                .animation(Motion.quick, value: shown)
            }
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: selection != nil, action: onNext)
            LinkButton(title: "I don't know my dog's breed yet") {
                choose(OnboardingConfig.breeds[0])
                onNext()
            }
        }
        .onAppear { selection = model.answer(DogProfile.Key.breed) }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func choose(_ breed: String) {
        selection = breed
        model.setAnswer(breed, for: DogProfile.Key.breed)
        searching = false
    }
}
