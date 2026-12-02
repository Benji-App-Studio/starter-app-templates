import SwiftData
import SwiftUI

/// The log sheet: pick a food from the built-in list or type the numbers by hand, for the meal and
/// day it was opened with. Saving closes the sheet; the day behind it then trims its rings.
struct LogFoodSheet: View {
    let request: LogRequest

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var meal: Meal
    @State private var mode = LogMode.search
    @State private var query = ""
    @State private var servings = 1.0
    @State private var entry = ManualEntry()
    @State private var notice: Notice?
    @State private var picks = 0
    @FocusState private var focusedField: LogField?

    init(request: LogRequest) {
        self.request = request
        _meal = State(initialValue: request.meal)
    }

    private var canSave: Bool {
        switch mode {
        case .search: false
        case .food: true
        case .manual: entry.parsedCalories != nil
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    MealPicker(selection: $meal)
                    ZStack(alignment: .top) {
                        switch mode {
                        case .search:
                            FoodSearchSection(query: $query, focus: $focusedField, onPick: pick, onManual: showManual, onScan: scan)
                                .transition(.opacity)
                        case .food(let food):
                            SelectedFoodPanel(food: food, servings: $servings) { setMode(.search) }
                                .transition(.opacity)
                        case .manual:
                            ManualEntryForm(entry: $entry, focus: $focusedField) { setMode(.search) }
                                .transition(.opacity)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.paper)
            .navigationTitle(request.day == DayKey.today ? "Log food" : "Log food for \(DayKey.title(for: request.day))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.paper, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark", role: .cancel) { dismiss() }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focusedField = nil }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if mode != .search {
                    PrimaryButton(title: "Add to \(meal.label.lowercased())", isEnabled: canSave, action: save)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(Theme.paper)
                }
            }
            .sensoryFeedback(.selection, trigger: picks)
            .noticeAlert($notice)
        }
        .presentationDetents([.fraction(0.7), .large])
        .presentationBackground(Theme.paper)
    }

    private func setMode(_ newMode: LogMode) {
        withAnimation(Motion.step) { mode = newMode }
    }

    private func pick(_ food: Food) {
        picks += 1
        servings = 1
        setMode(.food(food))
    }

    private func showManual() {
        setMode(.manual)
    }

    private func scan() {
        guard let scanner = FoodScanning.scanner else { return }
        Task {
            if let estimate = await scanner.scan() {
                entry = ManualEntry(estimate: estimate)
                setMode(.manual)
            }
        }
    }

    private func save() {
        switch mode {
        case .search:
            return
        case .food(let food):
            insert(FoodLog(
                day: request.day,
                meal: meal,
                name: food.name,
                servings: servings,
                calories: Int((Double(food.calories) * servings).rounded()),
                protein: food.protein * servings,
                carbs: food.carbs * servings,
                fat: food.fat * servings
            ))
        case .manual:
            guard let calories = entry.parsedCalories else {
                notice = Notice(title: "Calories needed", message: "Enter the calories for this food.")
                return
            }
            guard let protein = ManualEntry.grams(entry.protein),
                  let carbs = ManualEntry.grams(entry.carbs),
                  let fat = ManualEntry.grams(entry.fat) else {
                notice = Notice(title: "Check the grams", message: "Protein, carbs and fat must be numbers, or left empty.")
                return
            }
            insert(FoodLog(
                day: request.day,
                meal: meal,
                name: entry.displayName,
                servings: 1,
                calories: calories,
                protein: protein,
                carbs: carbs,
                fat: fat
            ))
        }
    }

    private func insert(_ log: FoodLog) {
        context.insert(log)
        do {
            try context.save()
            dismiss()
        } catch {
            context.delete(log)
            notice = Notice(title: "Could not save", message: "The food was not added. Try again.")
        }
    }
}
