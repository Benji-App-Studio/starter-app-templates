import SwiftUI

/// "Track calories burned?" Your sex, weight, height and birth date make the calorie estimate
/// yours; Later keeps the estimate for a typical adult. Nothing leaves the phone.
struct CaloriesStep: View {
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @State private var sex: Sex = .female
    @State private var weight = ""
    @State private var heightMain = ""
    @State private var heightInches = ""
    @State private var birthDate = Calendar.current.date(byAdding: .year, value: -30, to: .now) ?? .now
    @State private var metric = true
    @FocusState private var focused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Track calories burned?")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Lithe estimates the calories each class burns. Add your details for a closer number. They stay on this iPhone.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Sex").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    FlowLayout {
                        ForEach(Sex.allCases) { option in
                            ChoicePill(title: option.title, isSelected: sex == option) { sex = option }
                        }
                    }
                }

                Picker("Units", selection: $metric) {
                    Text("kg, cm").tag(true)
                    Text("lb, ft").tag(false)
                }
                .pickerStyle(.segmented)

                VStack(spacing: 0) {
                    field("Weight", text: $weight, unit: metric ? "kg" : "lb")
                    Divider().overlay(Theme.hairline)
                    if metric {
                        field("Height", text: $heightMain, unit: "cm")
                    } else {
                        HStack {
                            field("Height", text: $heightMain, unit: "ft")
                            field("", text: $heightInches, unit: "in")
                        }
                    }
                    Divider().overlay(Theme.hairline)
                    DatePicker("Birth date", selection: $birthDate, in: ...Date.now, displayedComponents: .date)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top) {
            HStack {
                Spacer()
                Button { onDone() } label: {
                    Text("Later")
                        .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .font(Theme.Typeface.callout.weight(.semibold))
                .padding(.horizontal, Theme.Spacing.md)
            }
            .background(Theme.background)
        }
        .safeAreaInset(edge: .bottom) {
            // Hidden while typing, so it never sits over the fields above the keyboard.
            if !focused {
                PrimaryButton(title: "Get my first class") { save() }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xs)
                    .background(Theme.background)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focused = false }
            }
        }
        .sensoryFeedback(.selection, trigger: sex)
        .onAppear(perform: load)
    }

    private func field(_ title: String, text: Binding<String>, unit: String) -> some View {
        HStack {
            if !title.isEmpty {
                Text(title).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
            }
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .focused($focused)
                .font(Theme.Typeface.body.monospacedDigit())
                .accessibilityLabel(title.isEmpty ? "Inches" : "\(title) in \(unit)")
            Text(unit).font(Theme.Typeface.body).foregroundStyle(Theme.secondary)
        }
        .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
    }

    private func load() {
        sex = model.sex ?? .female
        metric = model.usesMetric
        if let date = model.birthDate { birthDate = date }
        if let kg = model.weightKg {
            weight = metric ? String(format: "%.0f", kg) : String(format: "%.0f", kg / 0.453592)
        }
        if let cm = model.heightCm {
            if metric {
                heightMain = String(format: "%.0f", cm)
            } else {
                let inches = Int((cm / 2.54).rounded())
                heightMain = "\(inches / 12)"
                heightInches = "\(inches % 12)"
            }
        }
    }

    private func save() {
        model.sex = sex
        model.usesMetric = metric
        model.birthDate = birthDate
        model.tracksCalories = true
        if let value = Double(weight.replacingOccurrences(of: ",", with: ".")), value > 0 {
            model.weightKg = metric ? value : value * 0.453592
        }
        let main = Double(heightMain.replacingOccurrences(of: ",", with: ".")) ?? 0
        let inches = Double(heightInches.replacingOccurrences(of: ",", with: ".")) ?? 0
        let cm = metric ? main : (main * 12 + inches) * 2.54
        if cm > 0 { model.heightCm = cm }
        onDone()
    }
}
