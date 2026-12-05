import SwiftUI

/// The food list: check foods off, or add one that isn't listed.
struct FoodPicker: View {
    let selected: [String]
    let done: ([String]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var picks: [String] = []
    @State private var custom: [String] = []
    @State private var newFood = ""
    @FocusState private var adding: Bool

    private var foods: [Food] {
        FoodsConfig.all + custom.map { Food(name: $0, category: "Food", icon: "icon-solids") }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        TextField("Add Food", text: $newFood)
                            .focused($adding)
                            .submitLabel(.done)
                            .onSubmit(addCustom)
                        Button("Add", action: addCustom)
                            .disabled(newFood.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                Section {
                    ForEach(foods) { food in
                        Button {
                            if let index = picks.firstIndex(of: food.name) { picks.remove(at: index) } else { picks.append(food.name) }
                        } label: {
                            HStack(spacing: Theme.Spacing.sm) {
                                ArtIcon(name: food.icon, size: 40)
                                VStack(alignment: .leading) {
                                    Text(food.name).foregroundStyle(Theme.ink)
                                    Text(food.category).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                                }
                                Spacer()
                                Image(systemName: picks.contains(food.name) ? "checkmark.circle.fill" : "plus.circle")
                                    .font(.title2)
                                    .foregroundStyle(picks.contains(food.name) ? Theme.accent : Theme.muted)
                                    .contentTransition(.symbolEffect(.replace))
                            }
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(picks.contains(food.name) ? .isSelected : [])
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Solids")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        done(picks)
                        dismiss()
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: picks)
        }
        .onAppear {
            picks = selected
            custom = selected.filter { name in !FoodsConfig.all.contains { $0.name == name } }
        }
    }

    private func addCustom() {
        let name = newFood.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        if !foods.contains(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame }) { custom.insert(name, at: 0) }
        if !picks.contains(name) { picks.append(name) }
        newFood = ""
    }
}
