import SwiftData
import SwiftUI

/// The log sheet: pick a food from the built-in list or type the numbers by hand, for the meal and
/// day it was opened with. Saving closes the sheet; the day behind it then trims its rings.
///
/// The keyboard never hides the Add button: the button is a bottom inset, which rides above the
/// keyboard, the sheet grows to full height as soon as a field is focused, and the focused field is
/// scrolled into view.
struct LogFoodSheet: View {
    let request: LogRequest

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var meal: Meal
    @State private var mode = LogMode.search
    @State private var query = ""
    @State private var servings = 1.0
    @State private var entry = ManualEntry()
    @State private var showsMissing = false
    @State private var failedAdds = 0
    @State private var notice: Notice?
    @State private var picks = 0
    @State private var detent = Self.compactDetent
    @State private var confirmsDiscard = false
    @FocusState private var focusedField: LogField?

    private static let compactDetent = PresentationDetent.fraction(0.7)

    init(request: LogRequest) {
        self.request = request
        _meal = State(initialValue: request.meal)
    }

    /// Where the focused field sits in the by-hand form, for the keyboard bar's Previous and Next.
    /// Number pads have no Return key, so Next is how you move down the form.
    private var manualIndex: Int? {
        focusedField.flatMap { ManualEntry.order.firstIndex(of: $0) }
    }

    /// Typed numbers that would be lost by closing the sheet.
    private var hasUnsavedEntry: Bool {
        mode == .manual && entry.hasNumbers
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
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
                                ManualEntryForm(entry: $entry, showsMissing: showsMissing, focus: $focusedField, onNext: focusNext(after:)) {
                                    setMode(.search)
                                }
                                .transition(.opacity)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.xs)
                    .padding(.bottom, Theme.Spacing.lg)
                }
                .onChange(of: focusedField) { _, field in
                    guard let field else { return }
                    detent = .large
                    withAnimation(reduceMotion ? nil : Motion.step) {
                        proxy.scrollTo(field, anchor: .center)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.paper)
            .navigationTitle(request.day == DayKey.today ? "Log food" : "Log food for \(DayKey.title(for: request.day))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.paper, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark", role: .cancel, action: close)
                        .confirmationDialog("Discard this food?", isPresented: $confirmsDiscard, titleVisibility: .visible) {
                            Button("Discard", role: .destructive) { dismiss() }
                            Button("Keep editing", role: .cancel) {}
                        } message: {
                            Text("What you typed has not been added yet.")
                        }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    if let index = manualIndex, index > 0 {
                        Button("Previous field", systemImage: "chevron.up") { move(by: -1) }
                    }
                    Spacer()
                    if let index = manualIndex, index < ManualEntry.order.count - 1 {
                        Button("Next") { move(by: 1) }
                    }
                    Button("Done") { focusedField = nil }
                        .bold()
                }
            }
            .safeAreaInset(edge: .bottom) {
                if mode != .search {
                    PrimaryButton(title: "Add to \(meal.label.lowercased())", action: save)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(Theme.paper)
                }
            }
            .sensoryFeedback(.selection, trigger: picks)
            .sensoryFeedback(.error, trigger: failedAdds)
            .noticeAlert($notice)
        }
        .presentationDetents([Self.compactDetent, .large], selection: $detent)
        .presentationBackground(Theme.paper)
        .interactiveDismissDisabled(hasUnsavedEntry)
    }

    private func setMode(_ newMode: LogMode) {
        withAnimation(Motion.step) { mode = newMode }
    }

    private func pick(_ food: Food) {
        picks += 1
        servings = 1
        focusedField = nil
        setMode(.food(food))
    }

    /// Opens the by-hand form, carrying over what was typed in the search as the name.
    private func showManual() {
        let typed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !typed.isEmpty {
            entry.name = typed
        }
        showsMissing = false
        setMode(.manual)
        let first: LogField = entry.name.isEmpty ? .name : .calories
        // Focus once the form is on screen, the next turn of the run loop.
        Task { focusedField = first }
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

    private func close() {
        if hasUnsavedEntry {
            confirmsDiscard = true
        } else {
            dismiss()
        }
    }

    private func focusNext(after field: LogField) {
        focusedField = next(from: field, by: 1)
    }

    private func move(by offset: Int) {
        guard let field = focusedField else { return }
        focusedField = next(from: field, by: offset)
    }

    /// The neighbouring by-hand field, or nil past either end (which puts the keyboard away).
    private func next(from field: LogField, by offset: Int) -> LogField? {
        guard let index = ManualEntry.order.firstIndex(of: field) else { return nil }
        let target = index + offset
        return ManualEntry.order.indices.contains(target) ? ManualEntry.order[target] : nil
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
            guard let calories = entry.parsedCalories,
                  let protein = ManualEntry.grams(entry.protein),
                  let carbs = ManualEntry.grams(entry.carbs),
                  let fat = ManualEntry.grams(entry.fat) else {
                rejectEntry()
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

    /// A failed Add: flag every field that needs work, move to the first one and say why.
    private func rejectEntry() {
        showsMissing = true
        failedAdds += 1
        let field = entry.firstProblemField
        focusedField = field
        if let field, let reason = entry.problem(for: field, requireValue: true) {
            AccessibilityNotification.Announcement(reason).post()
        }
    }

    private func insert(_ log: FoodLog) {
        context.insert(log)
        do {
            try context.save()
            dismiss()
        } catch {
            context.delete(log)
            notice = Notice(
                title: "Could not save",
                message: "The food was not added, and nothing you typed was lost. Tap Add again. If it keeps failing, restart the app."
            )
        }
    }
}
