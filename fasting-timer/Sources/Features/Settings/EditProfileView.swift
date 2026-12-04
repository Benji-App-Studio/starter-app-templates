import SwiftUI

/// Account details. Edits write the same answer keys onboarding wrote, so the plan, goals and
/// daily targets update everywhere at once.
struct EditProfileView: View {
    @Environment(AppModel.self) private var model
    @State private var name = ""
    @State private var birthday = Profile.defaultBirthday
    @State private var height = 168.0
    @State private var target = 65.0
    @State private var gender = ""
    @State private var activity = ""
    @State private var units = "metric"
    @State private var saves = 0

    private var profile: Profile { model.profile }

    var body: some View {
        Form {
            Section("You") {
                TextField("Name", text: $name)
                    .textContentType(.givenName)
                    .onSubmit { save(name.trimmingCharacters(in: .whitespaces).nilIfEmpty, Profile.Key.name) }
                picker("Gender", id: "gender", systemImage: "person", selection: $gender)
                DatePicker("Birthday", selection: $birthday, in: ...Date.now, displayedComponents: .date)
            }
            Section("Body") {
                Picker("Units", selection: $units) {
                    Text("Metric").tag("metric")
                    Text("Imperial").tag("imperial")
                }
                Stepper(value: $height, in: 120...220, step: 1) {
                    LabeledContent("Height", value: Units.height(height, metric: profile.usesMetric))
                }
                Stepper(value: $target, in: 35...200, step: 0.5) {
                    LabeledContent("Goal weight", value: Units.weight(target, metric: profile.usesMetric))
                }
            }
            Section {
                picker("Activity", id: "activity", systemImage: "figure.walk", selection: $activity)
            } footer: {
                Text("Sets your daily step goal (now \(profile.stepGoal.formatted())) and calorie target.")
            }
        }
        .tint(Theme.accent)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Account details")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: saves)
        .onAppear {
            name = profile.name == "You" ? "" : profile.name
            birthday = profile.birthday
            height = profile.heightCm
            target = profile.targetKg
            gender = profile.gender
            activity = profile.activity
            units = profile.usesMetric ? "metric" : "imperial"
        }
        .onDisappear { save(name.trimmingCharacters(in: .whitespaces).nilIfEmpty, Profile.Key.name) }
        .onChange(of: birthday) { _, value in save(Profile.dateFormatter.string(from: value), Profile.Key.birthday) }
        .onChange(of: height) { _, value in save(String(value), Profile.Key.height) }
        .onChange(of: target) { _, value in save(String(value), Profile.Key.target) }
        .onChange(of: gender) { _, value in save(value, "gender") }
        .onChange(of: activity) { _, value in save(value, "activity") }
        .onChange(of: units) { _, value in save(value, Profile.Key.units) }
    }

    private func picker(_ title: String, id: String, systemImage: String, selection: Binding<String>) -> some View {
        Picker(selection: selection) {
            ForEach(Self.options(for: id)) { Text($0.title).tag($0.id) }
        } label: {
            Label(title, systemImage: systemImage)
        }
    }

    private func save(_ value: String?, _ key: String) {
        guard model.answer(key) != value else { return }
        model.setAnswer(value, for: key)
        saves += 1
    }

    private static func options(for id: String) -> [OnboardingOption] {
        guard let step = OnboardingConfig.steps.first(where: { $0.id == id }), case .single(let options) = step.kind else { return [] }
        return options
    }
}
