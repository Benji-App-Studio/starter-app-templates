import SwiftData
import SwiftUI

/// Change a drink, or make a new one.
struct DrinkEditor: View {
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
    @State private var asksDelete = false
    @State private var failed: Notice?
    @FocusState private var isNaming: Bool

    init(beverage: Beverage?, order: Int) {
        self.beverage = beverage
        self.order = order
        _name = State(initialValue: beverage?.name ?? "")
        _cup = State(initialValue: beverage?.cup ?? .glass)
        _color = State(initialValue: beverage?.hex ?? BeverageCatalog.palette[2])
        _sizeMl = State(initialValue: beverage?.sizeMl ?? 250)
        _hydration = State(initialValue: beverage?.hydration ?? 100)
        _caffeine = State(initialValue: beverage?.caffeineMg ?? 0)
        _sugary = State(initialValue: beverage?.sugary ?? false)
        _alcohol = State(initialValue: beverage?.alcohol ?? false)
    }

    private var cleanName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        SheetPage(title: beverage == nil ? "New drink" : "Change drink") {
            HStack(spacing: Theme.Spacing.md) {
                CupLevel(style: cup, color: color, level: 0.7).frame(width: 62, height: 78)
                TextField("Name of the drink", text: $name)
                    .font(Theme.Typeface.number)
                    .foregroundStyle(Theme.ink)
                    .focused($isNaming)
                    .submitLabel(.done)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.button)
                    .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.tile))
            }
            .animation(Motion.quick, value: color)
            Card {
                CardTitle("Cup")
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: Theme.Spacing.xs) {
                    ForEach(CupStyle.allCases) { style in cupButton(style) }
                }
                RowLine()
                CardTitle("Colour")
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: Theme.Spacing.xs) {
                    ForEach(Array(BeverageCatalog.palette.enumerated()), id: \.element) { index, hex in colorButton(hex, index) }
                }
            }
            Card(spacing: 0) {
                stepper("Usual size", Volume.amount(sizeMl, in: settings.unit), $sizeMl, 50...2000, settings.unit == .ml ? 50 : Volume.fromOz(1))
                RowLine()
                stepper("Counts as water", "\(hydration)%", $hydration, 0...100, 5)
                RowLine()
                stepper("Caffeine", "\(caffeine) mg", $caffeine, 0...300, 5)
                RowLine()
                Toggle("Sugary", isOn: $sugary).frame(minHeight: Theme.Size.row)
                RowLine()
                Toggle("Alcohol", isOn: $alcohol).frame(minHeight: Theme.Size.row)
            }
            .font(Theme.Typeface.strong)
            .foregroundStyle(Theme.ink)
            .tint(Theme.accent)
            if let beverage, beverage.isCustom {
                QuietButton(title: "Delete this drink", color: Theme.danger) { asksDelete = true }
                    .frame(maxWidth: .infinity)
                    .confirmationDialog("Delete \(beverage.name)?", isPresented: $asksDelete, titleVisibility: .visible) {
                        Button("Delete", role: .destructive) { delete(beverage) }
                    } message: {
                        Text("Drinks that you logged stay in your days.")
                    }
            }
        } foot: {
            MainButton(title: "Save", ground: .card, action: save)
                .disabled(cleanName.isEmpty)
                .opacity(cleanName.isEmpty ? 0.45 : 1)
        }
        .noticeAlert($failed)
        .task {
            guard beverage == nil else { return }
            try? await Task.sleep(for: .milliseconds(650))
            isNaming = true
        }
    }

    private func cupButton(_ style: CupStyle) -> some View {
        Button { cup = style } label: {
            CupIcon(style: style, color: style == cup ? color : 0x9DB4BE)
                .frame(height: 42)
                .frame(maxWidth: .infinity, minHeight: 62)
                .background(style == cup ? Theme.well : .clear, in: .rect(cornerRadius: 12))
                .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .accessibilityLabel(style.title)
        .accessibilityAddTraits(style == cup ? .isSelected : [])
    }

    private func colorButton(_ hex: UInt32, _ index: Int) -> some View {
        Button { color = hex } label: {
            Circle()
                .fill(Color(hex: hex))
                .padding(hex == color ? 5 : 1)
                .overlay { if hex == color { Circle().strokeBorder(Theme.ink, lineWidth: 2.5) } }
                .frame(width: 36, height: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .accessibilityLabel("Colour \(index + 1)")
        .accessibilityAddTraits(hex == color ? .isSelected : [])
    }

    private func stepper(_ title: String, _ value: String, _ binding: Binding<Int>, _ range: ClosedRange<Int>, _ step: Int) -> some View {
        Stepper(value: binding, in: range, step: step) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(value).font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
    }

    private func save() {
        let drink: Beverage
        if let beverage { drink = beverage } else {
            drink = Beverage(id: "custom-\(UUID().uuidString)", name: cleanName, sizeMl: sizeMl, hydration: hydration,
                             caffeineMg: caffeine, sugary: sugary, alcohol: alcohol, cup: cup, colorHex: color,
                             enabled: true, order: order, free: false, isCustom: true)
            context.insert(drink)
        }
        drink.name = cleanName
        drink.cup = cup
        drink.colorHex = Int(color)
        drink.sizeMl = sizeMl
        drink.hydration = hydration
        drink.caffeineMg = caffeine
        drink.sugary = sugary
        drink.alcohol = alcohol
        finish()
    }

    private func delete(_ beverage: Beverage) {
        context.delete(beverage)
        finish()
    }

    private func finish() {
        do {
            try context.save()
            dismiss()
        } catch {
            context.rollback()
            failed = Notice(title: "That was not saved", message: "Your phone could not save it, usually because storage is full. Try again.")
        }
    }
}
