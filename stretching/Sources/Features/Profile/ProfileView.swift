import SwiftUI

/// Your name, the answers from the chat (all editable), your level, and the body stats used for the
/// calorie estimate.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var birthDate = Date.now
    @State private var weight: Double?
    @State private var height: Double?
    @State private var hasLoaded = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: Theme.Spacing.md) {
                        UserAvatar(size: 56)
                        TextField("Your name", text: $model.name)
                            .textContentType(.givenName)
                            .font(Theme.Typeface.headline)
                    }
                }

                Section {
                    Picker("Level", selection: $model.level) {
                        ForEach(Level.allCases) { Text($0.title).tag($0) }
                    }
                    choicePicker("Main goal", selection: $model.goal)
                    choicePicker("Stretching so far", selection: $model.familiarity)
                    choicePicker("Flexibility", selection: $model.flexibility)
                } header: {
                    Text("Stretching")
                } footer: {
                    Text(model.level.detail + ".")
                }

                Section {
                    choicePicker("Day to day", selection: $model.routine)
                    choicePicker("Exercise", selection: $model.exercise)
                    choicePicker("Sleep", selection: $model.sleep)
                    choicePicker("Water", selection: $model.water)
                    NavigationLink {
                        PreferencesEditor()
                    } label: {
                        LabeledContent("Activities", value: model.preferences.isEmpty
                                       ? "None" : "\(model.preferences.count) chosen")
                    }
                } header: {
                    Text("Your days")
                } footer: {
                    Text("Home shows rows for your activities, desk days and active weeks.")
                }

                Section {
                    Toggle("Track calories", isOn: $model.tracksCalories)
                    if model.tracksCalories {
                        choicePicker("Sex", selection: $model.sex)
                        DatePicker("Birth date", selection: $birthDate, in: ...Date.now, displayedComponents: .date)
                        Picker("Units", selection: $model.usesMetric) {
                            Text("kg, cm").tag(true)
                            Text("lb, in").tag(false)
                        }
                        LabeledContent("Weight") {
                            TextField(model.usesMetric ? "kg" : "lb", value: $weight, format: .number.precision(.fractionLength(0...1)))
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                        }
                        LabeledContent("Height") {
                            TextField(model.usesMetric ? "cm" : "in", value: $height, format: .number.precision(.fractionLength(0)))
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                } header: {
                    Text("Body")
                } footer: {
                    Text("Used only to estimate calories, on this iPhone. Leave it blank for a rough estimate.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .foregroundStyle(Theme.ink)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .onAppear(perform: load)
            .onChange(of: birthDate) { old, value in
                // load() sets a default first; only a change made after that is saved.
                if old != value, model.birthDate != nil || hasLoaded { model.birthDate = value }
                hasLoaded = true
            }
            .onChange(of: weight) { _, value in
                model.weightKg = value.map { model.usesMetric ? $0 : $0 * 0.453_592 }
            }
            .onChange(of: height) { _, value in
                model.heightCm = value.map { model.usesMetric ? $0 : $0 * 2.54 }
            }
            .onChange(of: model.usesMetric) { _, _ in load() }
            .sensoryFeedback(.selection, trigger: model.level)
        }
    }

    private func load() {
        birthDate = model.birthDate ?? Calendar.current.date(byAdding: .year, value: -30, to: .now) ?? .now
        weight = model.weightKg.map { model.usesMetric ? $0 : $0 / 0.453_592 }
        height = model.heightCm.map { model.usesMetric ? $0 : $0 / 2.54 }
    }

    private func choicePicker<Choice: ChatChoice>(_ title: String, selection: Binding<Choice?>) -> some View {
        Picker(title, selection: selection) {
            Text("Not set").tag(Choice?.none)
            ForEach(Array(Choice.allCases)) { choice in
                Text(choice.title).tag(Optional(choice))
            }
        }
    }
}
