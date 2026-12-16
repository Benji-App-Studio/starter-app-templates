import SwiftData
import SwiftUI

/// Edit a drink, or create one: name, cup, colour, size, how much it hydrates, caffeine, sugar and
/// alcohol. Custom drinks can be deleted; built-in ones can be reset by Delete all data.
struct BeverageEditor: View {
    let beverage: Beverage?
    let order: Int

    @Environment(HydrationSettings.self) private var settings
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var cup: CupStyle
    @State private var color: UInt32
    @State private var sizeMl: Int
    @State private var hydration: Int
    @State private var caffeine: Int
    @State private var sugary: Bool
    @State private var alcohol: Bool
    @State private var confirmsDelete = false
    @State private var saved = 0

    init(beverage: Beverage?, order: Int) {
        self.beverage = beverage
        self.order = order
        _name = State(initialValue: beverage?.name ?? "")
        _cup = State(initialValue: beverage?.cup ?? .glass)
        _color = State(initialValue: beverage?.hex ?? BeverageCatalog.palette[0])
        _sizeMl = State(initialValue: beverage?.sizeMl ?? 250)
        _hydration = State(initialValue: beverage?.hydration ?? 100)
        _caffeine = State(initialValue: beverage?.caffeineMg ?? 0)
        _sugary = State(initialValue: beverage?.sugary ?? false)
        _alcohol = State(initialValue: beverage?.alcohol ?? false)
    }

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        CupLevel(style: cup, color: color, level: 0.7)
                            .frame(width: 90, height: 120)
                            .animation(Motion.quick, value: cup)
                            .animation(Motion.quick, value: color)
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                    TextField("Name", text: $name)
                        .font(Theme.Typeface.headline)
                }
                Section("Cup") {
                    ScrollView(.horizontal) {
                        HStack(spacing: Theme.Spacing.sm) {
                            ForEach(CupStyle.allCases) { style in
                                Button { cup = style } label: {
                                    CupIcon(style: style, color: style == cup ? color : 0xB7C2D0)
                                        .frame(width: 34, height: 44)
                                        .padding(Theme.Spacing.xs)
                                        .background(style == cup ? Theme.accentWash : .clear, in: .rect(cornerRadius: Theme.Radius.small))
                                }
                                .buttonStyle(PressStyle())
                                .accessibilityLabel(style.title)
                                .accessibilityAddTraits(style == cup ? .isSelected : [])
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }
                Section("Colour") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: Theme.Spacing.sm) {
                        ForEach(BeverageCatalog.palette, id: \.self) { hex in
                            Button { color = hex } label: {
                                Circle()
                                    .fill(Color(light: hex, dark: hex))
                                    .frame(width: Theme.Size.swatch, height: Theme.Size.swatch)
                                    .overlay(Circle().strokeBorder(.white, lineWidth: hex == color ? 3 : 0))
                                    .overlay(Circle().strokeBorder(Theme.ink.opacity(hex == color ? 0.6 : 0), lineWidth: 1))
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel("Colour \(BeverageCatalog.palette.firstIndex(of: hex).map { $0 + 1 } ?? 0)")
                            .accessibilityAddTraits(hex == color ? .isSelected : [])
                        }
                    }
                }
                Section {
                    Stepper(value: $sizeMl, in: 50...2000, step: settings.unit == .ml ? 50 : Volume.fromOz(2)) {
                        LabeledContent("Usual size", value: Volume.amount(sizeMl, in: settings.unit))
                    }
                    Picker("Hydration", selection: $hydration) {
                        ForEach(BeverageCatalog.hydrationChoices, id: \.self) { Text("\($0)%").tag($0) }
                    }
                    Picker("Caffeine", selection: $caffeine) {
                        ForEach(Array(Set(BeverageCatalog.caffeineChoices + [caffeine])).sorted(), id: \.self) { Text("\($0) mg").tag($0) }
                    }
                    Toggle("Sugary", isOn: $sugary).tint(Theme.accent)
                    Toggle("Alcohol", isOn: $alcohol).tint(Theme.accent)
                } footer: {
                    Text("Hydration is the share of the drink that counts towards your goal.")
                }
                if let beverage, beverage.isCustom {
                    Section {
                        Button("Delete drink", role: .destructive) { confirmsDelete = true }
                    }
                }
            }
            .tint(Theme.accentInk)
            .navigationTitle(beverage == nil ? "New drink" : "Edit drink")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(trimmed.isEmpty)
                }
            }
            .confirmationDialog("Delete \(trimmed)?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: delete)
            } message: {
                Text("Drinks already logged keep their name and colour.")
            }
        }
        .presentationCornerRadius(Theme.Radius.sheet)
        .haptic(.selection, trigger: cup, enabled: settings.haptics)
        .haptic(.selection, trigger: color, enabled: settings.haptics)
        .haptic(.success, trigger: saved, enabled: settings.haptics)
    }

    private func save() {
        let target = beverage ?? {
            let new = Beverage(id: "custom-\(UUID().uuidString)", name: trimmed, sizeMl: sizeMl, hydration: hydration,
                               caffeineMg: caffeine, sugary: sugary, alcohol: alcohol, cup: cup, colorHex: color,
                               enabled: true, order: order, free: false, isCustom: true)
            context.insert(new)
            return new
        }()
        target.name = trimmed
        target.cup = cup
        target.colorHex = Int(color)
        target.sizeMl = sizeMl
        target.hydration = hydration
        target.caffeineMg = caffeine
        target.sugary = sugary
        target.alcohol = alcohol
        try? context.save()
        saved += 1
        Task {
            try? await Task.sleep(for: Motion.addLinger)
            dismiss()
        }
    }

    private func delete() {
        if let beverage { context.delete(beverage) }
        try? context.save()
        dismiss()
    }
}
