import SwiftUI

/// "Track calories burned?" First a plain choice, Track or Don't track. Track opens a short form:
/// gender, weight, height and date of birth, each picked on a wheel under the form, so the numbers
/// are always real. Later keeps the estimate for a typical adult. Nothing leaves the phone.
struct CaloriesStep: View {
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var asking = true
    @State private var sex: Sex?
    @State private var metric = true
    @State private var weight = 65
    @State private var hasWeight = false
    @State private var heightCm = 165
    @State private var heightFeet = 5
    @State private var heightInches = 5
    @State private var hasHeight = false
    @State private var birthDate = Calendar.current.date(byAdding: .year, value: -30, to: .now) ?? .now
    @State private var hasBirthDate = false
    @State private var editing: CaloriesField?

    private var isComplete: Bool { sex != nil && hasWeight && hasHeight && hasBirthDate }

    var body: some View {
        ZStack {
            if asking {
                question
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else {
                form
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
        .animation(Motion.step, value: asking)
        .sensoryFeedback(.selection, trigger: sex)
        .onAppear(perform: load)
    }

    // MARK: Track or not

    private var question: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                header(title: "Track calories burned?",
                       detail: "\(AppConfig.name) can estimate the calories each class burns. You can change this any time in your profile.")
                VStack(spacing: Theme.Spacing.sm) {
                    ChoiceRow(title: "Track", detail: "A closer number from your height and weight", symbol: "flame") {
                        asking = false
                    }
                    ChoiceRow(title: "Don't track", detail: "Minutes and points only", symbol: "minus.circle") {
                        model.tracksCalories = false
                        onDone()
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top) { topBar(showsBack: false) }
    }

    // MARK: The form

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                header(title: "Your details",
                       detail: "They make the calorie estimate yours, and they stay on this iPhone.")

                let sexLayout = typeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
                    : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
                sexLayout {
                    ForEach(Sex.allCases) { option in
                        OptionBox(title: option.title, isSelected: sex == option, fillsWidth: true) { sex = option }
                    }
                }

                VStack(spacing: Theme.Spacing.md) {
                    let pair = typeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(spacing: Theme.Spacing.md))
                        : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
                    pair {
                        FieldButton(label: "Weight", value: hasWeight ? weightText : nil,
                                    isActive: editing == .weight) { open(.weight) }
                        FieldButton(label: "Height", value: hasHeight ? heightText : nil,
                                    isActive: editing == .height) { open(.height) }
                    }
                    FieldButton(label: "Date of birth",
                                value: hasBirthDate ? birthDate.formatted(.dateTime.month(.abbreviated).day().year()) : nil,
                                symbol: "calendar", isActive: editing == .birthDate) { open(.birthDate) }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top) { topBar(showsBack: true) }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                if let editing {
                    wheelPanel(editing)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                PrimaryButton(title: "Get my first class", isEnabled: isComplete) { save() }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
                    .padding(.bottom, Theme.Spacing.xs)
            }
            .background(Theme.background)
            .animation(Motion.step, value: editing)
        }
        .onChange(of: metric) { _, isMetric in convertUnits(toMetric: isMetric) }
    }

    private func header(title: String, detail: String) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(detail)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func topBar(showsBack: Bool) -> some View {
        HStack {
            if showsBack {
                Button {
                    editing = nil
                    asking = true
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Back")
            }
            Spacer()
            Button { onDone() } label: {
                Text("Later")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .background(Theme.background)
    }

    // MARK: Wheels

    /// The wheel for one field, under the form where the keyboard would be, with Clear and Done.
    private func wheelPanel(_ field: CaloriesField) -> some View {
        VStack(spacing: 0) {
            HStack {
                Button("Clear") { clear(field) }
                Spacer()
                Button("Done") { editing = nil }
                    .fontWeight(.semibold)
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.accent)
            .padding(.horizontal, Theme.Spacing.gutter)
            .frame(minHeight: Theme.Size.tapTarget)
            .background(Theme.well)

            Group {
                switch field {
                case .weight:
                    HStack(spacing: 0) {
                        wheel("Weight", selection: $weight, values: metric ? Array(30...250) : Array(66...550))
                        unitWheel(metricTitle: "kg", imperialTitle: "lb")
                    }
                case .height:
                    HStack(spacing: 0) {
                        if metric {
                            wheel("Height", selection: $heightCm, values: Array(120...230))
                        } else {
                            wheel("Feet", selection: $heightFeet, values: Array(3...7), suffix: " ft")
                            wheel("Inches", selection: $heightInches, values: Array(0...11), suffix: " in")
                        }
                        unitWheel(metricTitle: "cm", imperialTitle: "ft, in")
                    }
                case .birthDate:
                    DatePicker("Date of birth", selection: $birthDate, in: birthRange, displayedComponents: .date)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                }
            }
            .frame(height: 200)
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .background(Theme.surface)
    }

    private func wheel(_ label: String, selection: Binding<Int>, values: [Int], suffix: String = "") -> some View {
        Picker(label, selection: selection) {
            ForEach(values, id: \.self) { Text("\($0)\(suffix)").monospacedDigit().tag($0) }
        }
        .pickerStyle(.wheel)
        .frame(maxWidth: .infinity)
        .clipped()
    }

    private func unitWheel(metricTitle: String, imperialTitle: String) -> some View {
        Picker("Units", selection: $metric) {
            Text(metricTitle).tag(true)
            Text(imperialTitle).tag(false)
        }
        .pickerStyle(.wheel)
        .frame(maxWidth: .infinity)
        .clipped()
    }

    // MARK: Values

    private var weightText: String { "\(weight) \(metric ? "kg" : "lb")" }

    private var heightText: String { metric ? "\(heightCm) cm" : "\(heightFeet) ft \(heightInches) in" }

    private var birthRange: ClosedRange<Date> {
        let calendar = Calendar.current
        let oldest = calendar.date(from: DateComponents(year: 1920, month: 1, day: 1)) ?? .distantPast
        let youngest = calendar.date(byAdding: .year, value: -13, to: .now) ?? .now
        return oldest...youngest
    }

    /// Opening a field takes the value the wheel shows, so Done alone keeps it.
    private func open(_ field: CaloriesField) {
        editing = field
        switch field {
        case .weight: hasWeight = true
        case .height: hasHeight = true
        case .birthDate: hasBirthDate = true
        }
    }

    private func clear(_ field: CaloriesField) {
        editing = nil
        switch field {
        case .weight: hasWeight = false
        case .height: hasHeight = false
        case .birthDate: hasBirthDate = false
        }
    }

    /// Switching units keeps the same weight and height, shown in the other unit.
    private func convertUnits(toMetric: Bool) {
        if toMetric {
            weight = min(250, max(30, Int((Double(weight) * 0.453_592).rounded())))
            heightCm = min(230, max(120, Int((Double(heightFeet * 12 + heightInches) * 2.54).rounded())))
        } else {
            weight = min(550, max(66, Int((Double(weight) / 0.453_592).rounded())))
            let inches = Int((Double(heightCm) / 2.54).rounded())
            heightFeet = min(7, max(3, inches / 12))
            heightInches = inches % 12
        }
    }

    private func load() {
        metric = model.usesMetric
        sex = model.sex
        // Start the wheels on a typical adult, in the units shown, until there is a real value.
        let kg = model.weightKg ?? 65
        weight = Int((metric ? kg : kg / 0.453_592).rounded())
        if let cm = model.heightCm {
            heightCm = Int(cm.rounded())
            let inches = Int((cm / 2.54).rounded())
            heightFeet = inches / 12
            heightInches = inches % 12
        }
        if let date = model.birthDate { birthDate = date }
        hasWeight = model.weightKg != nil
        hasHeight = model.heightCm != nil
        hasBirthDate = model.birthDate != nil
    }

    private func save() {
        model.sex = sex
        model.usesMetric = metric
        model.birthDate = birthDate
        model.tracksCalories = true
        model.weightKg = metric ? Double(weight) : Double(weight) * 0.453_592
        model.heightCm = metric ? Double(heightCm) : Double(heightFeet * 12 + heightInches) * 2.54
        onDone()
    }
}
