import SwiftUI

/// A food from a pack or a recipe of your own. Only the name and the calories are needed.
struct OwnFoodView: View {
    private enum Field: Hashable { case name, serving, calories, protein, carbs, fat }

    let onSave: (SavedFood, Bool) -> Void
    @State private var name: String
    @State private var serving = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    @State private var keeps = true
    @State private var problem: String?
    @FocusState private var focus: Field?

    init(name: String, onSave: @escaping (SavedFood, Bool) -> Void) {
        _name = State(initialValue: name.trimmingCharacters(in: .whitespaces))
        self.onSave = onSave
    }

    private var isReady: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && !calories.isEmpty }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                VStack(spacing: 0) {
                    line("Name", "Grandma's soup", $name, .name, limit: 60)
                    RowLine()
                    line("Amount", "1 bowl", $serving, .serving, limit: 30)
                }
                .card(padding: 0)
                VStack(spacing: 0) {
                    NumberField(title: "Calories", unit: "kcal", text: $calories, field: Field.calories, focus: $focus)
                    RowLine()
                    NumberField(title: "Carbs", unit: "g", text: $carbs, field: Field.carbs, focus: $focus, allowsDecimals: true)
                    RowLine()
                    NumberField(title: "Protein", unit: "g", text: $protein, field: Field.protein, focus: $focus, allowsDecimals: true)
                    RowLine()
                    NumberField(title: "Fat", unit: "g", text: $fat, field: Field.fat, focus: $focus, allowsDecimals: true)
                }
                .card(padding: 0)
                if let problem {
                    Text(problem).font(Theme.Typeface.callout).foregroundStyle(Theme.alert).frame(maxWidth: .infinity, alignment: .leading)
                }
                Toggle("Keep it in My foods", isOn: $keeps)
                    .font(Theme.Typeface.strong)
                    .foregroundStyle(Theme.ink)
                    .tint(Theme.accent)
                    .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
        }
        .scrollDismissesKeyboard(.interactively)
        .background { Theme.page.ignoresSafeArea() }
        .footBar {
            Button("Add it", action: save).buttonStyle(.primary).disabled(!isReady)
        }
        .navigationTitle("My own food")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { focus = name.isEmpty ? .name : .calories }
    }

    private func line(_ title: String, _ example: String, _ text: Binding<String>, _ field: Field, limit: Int) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink).accessibilityHidden(true)
            TextField(example, text: text)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.trailing)
                .focused($focus, equals: field)
                .submitLabel(.next)
                .onSubmit { focus = field == .name ? .serving : .calories }
                .onChange(of: text.wrappedValue) { _, typed in if typed.count > limit { text.wrappedValue = String(typed.prefix(limit)) } }
                .accessibilityLabel(title)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: 58)
        .contentShape(.rect)
        .onTapGesture { focus = field }
    }

    private func save() {
        problem = nil
        guard let kcal = Int(calories), (0...5000).contains(kcal) else {
            problem = "Type the calories for the amount above, up to 5,000."
            return focus = .calories
        }
        let grams = [carbs, protein, fat].map { Units.parse($0) ?? 0 }
        guard grams.allSatisfy({ (0...1000).contains($0) }) else {
            problem = "The grams are too high for one amount."
            return
        }
        // The grams can't hold much more energy than the calories; that is almost always a typing mistake.
        guard grams[0] * 4 + grams[1] * 4 + grams[2] * 9 <= Double(kcal) * 1.3 + 30 else {
            problem = "These grams have more energy than \(kcal) calories. Check the numbers."
            return
        }
        let amount = serving.trimmingCharacters(in: .whitespaces)
        onSave(SavedFood(name: name.trimmingCharacters(in: .whitespaces), serving: amount.isEmpty ? "1 serving" : amount,
                         calories: kcal, protein: grams[1], carbs: grams[0], fat: grams[2]), keeps)
    }
}
