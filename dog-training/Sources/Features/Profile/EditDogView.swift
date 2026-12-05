import SwiftUI

/// Edit what onboarding asked: name, gender, breed, age, birthday and whether the dog came from a
/// shelter. Saves into the same answers the rest of the app reads.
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

    private typealias Key = DogProfile.Key
    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }
    private var breeds: [String] {
        OnboardingConfig.breeds.contains(breed) ? OnboardingConfig.breeds : [breed] + OnboardingConfig.breeds
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                        .onChange(of: name) { _, value in if value.count > 20 { name = String(value.prefix(20)) } }
                    Picker("Gender", selection: $gender) {
                        Text("Boy").tag("boy")
                        Text("Girl").tag("girl")
                    }
                    Picker("Breed", selection: $breed) {
                        ForEach(breeds, id: \.self) { Text($0).tag($0) }
                    }
                }
                Section {
                    Picker("Age", selection: $age) {
                        ForEach(OnboardingConfig.ageOptions) { Text($0.title).tag($0.id) }
                    }
                    Toggle("I know the birthday", isOn: $knowsBirthday)
                    if knowsBirthday {
                        DatePicker("Birthday", selection: $birthday, in: ...Date.now, displayedComponents: .date)
                    }
                    Toggle("Adopted from a shelter", isOn: $fromShelter)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Edit profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(trimmed.isEmpty)
                }
            }
            .onAppear(perform: load)
        }
        .tint(Theme.accent)
        .sensoryFeedback(.success, trigger: saved)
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
        }
    }

    private func save() {
        model.setAnswer(trimmed, for: Key.name)
        model.setAnswer(gender, for: Key.gender)
        model.setAnswer(breed, for: Key.breed)
        model.setAnswer(age, for: Key.age)
        model.setAnswer(fromShelter ? "yes" : "no", for: Key.shelter)
        model.setAnswer(knowsBirthday ? DogProfile.dateFormatter.string(from: birthday) : nil, for: Key.birthday)
        saved += 1
        dismiss()
    }
}
