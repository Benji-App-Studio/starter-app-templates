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
    @FocusState private var focus: Field?

    private enum Field: Hashable { case name, weight, height }

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollViewReader { proxy in
            Form {
                Section {
                    HStack(spacing: Theme.Spacing.md) {
                        UserAvatar(size: 56)
                        TextField("Your name", text: $model.name)
                            .textContentType(.givenName)
                            .font(Theme.Typeface.headline)
                            .submitLabel(.done)
                            .focused($focus, equals: .name)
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
                        if model.birthDate == nil {
                            // No date saved: say so, like the other rows, and do not show a default.
                            LabeledContent("Birth date") {
                                Button("Not set") { model.birthDate = birthDate }
                                    .foregroundStyle(Theme.accent)
                            }
                        } else {
                            DatePicker("Birth date", selection: $birthDate, in: ...Date.now, displayedComponents: .date)
                        }
                        Picker("Units", selection: $model.usesMetric) {
                            Text("kg, cm").tag(true)
                            Text("lb, in").tag(false)
                        }
                        LabeledContent("Weight") {
                            HStack(spacing: Theme.Spacing.xs) {
                                TextField("Not set", value: $weight, format: .number.precision(.fractionLength(0...1)))
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .focused($focus, equals: .weight)
                                Text(model.usesMetric ? "kg" : "lb").foregroundStyle(Theme.secondary)
                            }
                        }
                        .id(Field.weight)
                        LabeledContent("Height") {
                            HStack(spacing: Theme.Spacing.xs) {
                                TextField("Not set", value: $height, format: .number.precision(.fractionLength(0)))
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .focused($focus, equals: .height)
                                Text(model.usesMetric ? "cm" : "in").foregroundStyle(Theme.secondary)
                            }
                        }
                        .id(Field.height)
                    }
                } header: {
                    Text("Body")
                } footer: {
                    Text("Used only to estimate calories, on this iPhone. Leave it blank for a rough estimate.")
                }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            // Room under the last rows while the number pad is up: its Done button floats over the
            // page, so the row in use must be able to rise clear of it.
            .contentMargins(.bottom, focus == .weight || focus == .height ? Theme.Size.tapTarget * 2 : 0, for: .scrollContent)
            .background(Theme.background)
            .foregroundStyle(Theme.ink)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
                // The number pad has no return key.
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focus = nil }
                }
            }
            .onChange(of: focus) { _, field in
                // The body fields are the last rows: bring the one in use above the number pad.
                guard let field, field != .name else { return }
                Task {
                    try? await Task.sleep(for: .milliseconds(350))
                    withAnimation { proxy.scrollTo(field, anchor: .center) }
                }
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
