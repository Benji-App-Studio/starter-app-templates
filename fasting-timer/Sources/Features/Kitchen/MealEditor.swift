import SwiftData
import SwiftUI

/// Write down a meal, or change one. Only the name is needed.
struct MealEditor: View {
    let meal: MealEntry?
    let slot: MealSlot
    var filled: MealDraft?
    @Environment(FastLog.self) private var log
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \MealEntry.date, order: .reverse) private var history: [MealEntry]
    @State private var draft = MealDraft()
    @State private var asksEnd = false
    @State private var asksDelete = false
    @FocusState private var field: Field?

    private enum Field { case name, kcal, carbs, protein, fat }

    /// Favourites first, then what was eaten last. Each name once.
    private var known: [MealEntry] {
        var seen = Set<String>()
        return (history.filter(\.isFavorite) + history).filter { seen.insert($0.name.lowercased()).inserted }.prefix(3).map(\.self)
    }

    var body: some View {
        SheetPage(title: meal == nil ? "Add a meal" : "Change the meal") {
            RowCard {
                TextField("What did you eat?", text: $draft.name)
                    .focused($field, equals: .name)
                    .submitLabel(.done)
                    .frame(minHeight: Theme.Size.row)
            }
            if meal == nil, !known.isEmpty {
                RowCard(title: "Eaten before") {
                    ForEach(Array(known.enumerated()), id: \.element.persistentModelID) { index, old in
                        if index > 0 { RowLine(inset: 40) }
                        Button { draft.fill(from: old); field = nil } label: {
                            SettingRow(symbol: old.isFavorite ? "heart.fill" : "arrow.counterclockwise", title: old.name) { Text(old.kilocalories > 0 ? "\(old.kilocalories) kcal" : "") }
                        }
                        .buttonStyle(SinkStyle())
                    }
                }
            }
            RowCard {
                FormRow(title: "Meal") {
                    Picker("Meal", selection: $draft.slot) { ForEach(MealSlot.allCases) { Text($0.title).tag($0) } }.rowMenu()
                }
                RowLine()
                DatePicker("When", selection: $draft.date, in: ...Date.now).frame(minHeight: Theme.Size.row)
                RowLine()
                number("Energy", "kcal", $draft.kilocalories, .kcal)
                RowLine()
                number("Carbs", "g", $draft.carbs, .carbs)
                RowLine()
                number("Protein", "g", $draft.protein, .protein)
                RowLine()
                number("Fat", "g", $draft.fat, .fat)
            }
            if meal != nil {
                RowCard {
                    Toggle("Keep as a favourite", isOn: $draft.isFavorite).tint(Theme.accent).frame(minHeight: Theme.Size.row)
                    RowLine()
                    Button { asksDelete = true } label: { SettingRow(symbol: "trash", title: "Delete this meal", color: Theme.danger) { EmptyView() } }
                        .buttonStyle(SinkStyle())
                }
            }
        } foot: {
            MainButton(title: "Save", action: trySave).disabled(!draft.isValid).opacity(draft.isValid ? 1 : 0.5)
        }
        .font(Theme.Typeface.strong)
        .foregroundStyle(Theme.ink)
        .tint(Theme.accentInk)
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            if let meal { draft = MealDraft(meal) } else if let filled { draft = filled } else {
                draft.slot = slot
                if known.isEmpty { field = .name }
            }
        }
        .confirmationDialog("Your candle still burns", isPresented: $asksEnd, titleVisibility: .visible) {
            Button("Yes, it ended my fast") { save(endsFast: true) }
            Button("No, it still burns") { save(endsFast: false) }
            Button("Cancel", role: .cancel) {}
        } message: { Text("Did this meal end your fast?") }
        .confirmationDialog("Delete this meal?", isPresented: $asksDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
        }
    }

    private func number(_ title: String, _ unit: String, _ text: Binding<String>, _ name: Field) -> some View {
        FormRow(title: title) {
            HStack(spacing: 6) {
                TextField("–", text: text).keyboardType(name == .kcal ? .numberPad : .decimalPad).multilineTextAlignment(.trailing).focused($field, equals: name).frame(minWidth: 60, minHeight: Theme.Size.hit)
                Text(unit).foregroundStyle(Theme.secondary)
            }
            .fixedSize()
        }
        .contentShape(.rect)
        .onTapGesture { field = name }
    }

    private func trySave() {
        if meal == nil, let fast = FastLog.running(in: context), draft.date > fast.startedAt { asksEnd = true } else { save(endsFast: false) }
    }

    private func save(endsFast: Bool) {
        let target = meal ?? MealEntry(date: draft.date, slot: draft.slot, name: "", kilocalories: 0)
        if meal == nil { context.insert(target) }
        draft.write(into: target)
        do { try context.save() } catch {
            context.rollback()
            log.failure = Notice(title: "Not saved", message: "The phone could not save this meal. Make some room on it and try again.")
            return
        }
        if endsFast, let fast = FastLog.running(in: context) { log.blowOut(fast, at: draft.date, context: context) }
        dismiss()
    }

    private func delete() {
        guard let meal else { return }
        context.delete(meal)
        do { try context.save() } catch { context.rollback() }
        dismiss()
    }
}
