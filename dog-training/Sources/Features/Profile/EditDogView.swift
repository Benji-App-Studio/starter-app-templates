import SwiftUI

/// Edit what onboarding asked, laid out as onboarding asked it: caps labels over a large underlined
/// name and breed (with breed pills), gender and age as answer chips, the birthday on a wheel card,
/// and the shelter toggle. Saves into the same answers the rest of the app reads.
struct EditDogView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var gender = "boy"
    @State private var breed = "Mixed breed"
    @State private var age = "young"
    @State private var knowsBirthday = false
    @State private var birthday = Date.now
    @State private var fromShelter = false
    @State private var saved = 0
    @State private var picksBirthday = false
    @FocusState private var focus: EditDogField?

    private typealias Key = DogProfile.Key
    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }
    /// Breed pills under the field: the matches for what is typed (with the typed breed itself when
    /// it is not listed), at most eight so the page stays short.
    private var breedSuggestions: [String] {
        let typed = breed.trimmingCharacters(in: .whitespaces)
        let all = OnboardingConfig.breeds
        guard !typed.isEmpty else { return Array(all.prefix(8)) }
        let matches = all.filter { $0.localizedCaseInsensitiveContains(typed) }
        let exact = all.contains { $0.caseInsensitiveCompare(typed) == .orderedSame }
        return Array((exact ? matches : [typed] + matches).prefix(8))
    }

    var body: some View {
        VStack(spacing: 0) {
            EditorHeader(title: "Edit profile", canSave: !trimmed.isEmpty, onClose: { dismiss() }, onSave: save)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    DogAvatar(size: Theme.Size.bigAvatar)
                        .frame(maxWidth: .infinity)
                    field("Name") {
                        UnderlineField(placeholder: "Dog's name", text: $name, isFocused: focus == .name, topPadding: 0) {
                            Text("\(name.count)/20")
                                .font(Theme.Typeface.caption.monospacedDigit())
                                .foregroundStyle(Theme.muted)
                        }
                        .textInputAutocapitalization(.words)
                        .focused($focus, equals: .name)
                        .submitLabel(.done)
                        .onChange(of: name) { _, value in if value.count > 20 { name = String(value.prefix(20)) } }
                    }
                    field("Gender") {
                        HStack(spacing: Theme.Spacing.xs) {
                            Chip(title: "Boy", isSelected: gender == "boy", fillsWidth: true) { gender = "boy" }
                            Chip(title: "Girl", isSelected: gender == "girl", fillsWidth: true) { gender = "girl" }
                        }
                    }
                    field("Breed") {
                        UnderlineField(placeholder: "Dog breed", text: $breed, isFocused: focus == .breed, topPadding: 0)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .focused($focus, equals: .breed)
                            .submitLabel(.done)
                        FlowLayout(spacing: Theme.Spacing.xs) {
                            ForEach(breedSuggestions, id: \.self) { option in
                                Chip(title: option, isSelected: breed == option) {
                                    breed = option
                                    focus = nil
                                }
                            }
                        }
                        .padding(.top, Theme.Spacing.xs)
                        .animation(Motion.quick, value: breedSuggestions)
                    }
                    field("Age") {
                        FlowLayout(spacing: Theme.Spacing.xs) {
                            ForEach(OnboardingConfig.ageOptions) { option in
                                Chip(title: option.title, isSelected: age == option.id) { age = option.id }
                            }
                        }
                    }
                    field("Birthday") {
                        HStack(spacing: Theme.Spacing.xs) {
                            Button { picksBirthday = true } label: {
                                Label(knowsBirthday ? birthday.formatted(date: .long, time: .omitted) : "Add birthday",
                                      systemImage: "birthday.cake")
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(knowsBirthday ? Theme.ink : Theme.accent)
                                    .padding(.horizontal, Theme.Spacing.md)
                                    .frame(minHeight: Theme.Size.tapTarget)
                                    .background(Theme.surface, in: .capsule)
                                    .overlay { Capsule().strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline) }
                                    .contentShape(.capsule)
                            }
                            .buttonStyle(PressStyle())
                            if knowsBirthday {
                                Button("Remove") { knowsBirthday = false }
                                    .font(Theme.Typeface.callout.weight(.semibold))
                                    .foregroundStyle(Theme.muted)
                                    .frame(minHeight: Theme.Size.tapTarget)
                                    .padding(.horizontal, Theme.Spacing.xs)
                                    .accessibilityLabel("Remove birthday")
                            }
                        }
                    }
                    Toggle(isOn: $fromShelter) {
                        Label("Adopted from a shelter", systemImage: "house")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                    }
                    .tint(Theme.accent)
                    .settingsCard()
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.quick, value: knowsBirthday)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Theme.background.ignoresSafeArea())
        .tint(Theme.accent)
        .sheet(isPresented: $picksBirthday) {
            VStack(spacing: Theme.Spacing.md) {
                Text("Birthday")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                DatePicker("Birthday", selection: $birthday, in: ...Date.now, displayedComponents: .date)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxHeight: Theme.Size.wheel)
                PrimaryButton(title: "Set birthday") {
                    knowsBirthday = true
                    picksBirthday = false
                }
                .dynamicTypeSize(...Theme.denseTypeLimit)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.xs)
            .presentationDetents([.height(Theme.Size.wheelSheet)])
            .presentationBackground(Theme.surface)
            .presentationCornerRadius(Theme.Radius.card)
        }
        .onAppear(perform: load)
        .sensoryFeedback(.success, trigger: saved)
        .sensoryFeedback(.selection, trigger: gender)
        .sensoryFeedback(.selection, trigger: age)
    }

    /// A small caps label over its control.
    private func field<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(label.uppercased())
                .font(Theme.Typeface.small.weight(.semibold))
                .tracking(1)
                .foregroundStyle(Theme.muted)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func load() {
        let dog = model.dog
        name = model.answer(Key.name) ?? ""
        gender = dog.gender
        breed = dog.breed
        age = dog.age
        fromShelter = dog.fromShelter
        if let date = dog.birthday {
            knowsBirthday = true
            birthday = date
        } else {
            // The wheel opens a year back, nearer most dogs' birthdays than today.
            birthday = Calendar.current.date(byAdding: .year, value: -1, to: .now) ?? .now
        }
    }

    private func save() {
        let typedBreed = breed.trimmingCharacters(in: .whitespaces)
        model.setAnswer(trimmed, for: Key.name)
        model.setAnswer(gender, for: Key.gender)
        model.setAnswer(typedBreed.isEmpty ? OnboardingConfig.breeds[0] : typedBreed, for: Key.breed)
        model.setAnswer(age, for: Key.age)
        model.setAnswer(fromShelter ? "yes" : "no", for: Key.shelter)
        model.setAnswer(knowsBirthday ? DogProfile.dateFormatter.string(from: birthday) : nil, for: Key.birthday)
        saved += 1
        dismiss()
    }
}
