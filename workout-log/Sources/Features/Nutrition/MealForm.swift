import SwiftData
import SwiftUI

/// Add or edit a meal by hand: the slot (preselected from the hour for a new meal), a name, calories
/// and the three macros. Save stays off until there is a name and a calorie count in range. A new
/// meal is saved on the day the Nutrition tab is showing.
struct MealForm: View {
    let route: MealEditorRoute
    let day: Date
    let onSave: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var slot = MealSlot.breakfast
    @State private var name = ""
    @State private var kcal: Double?
    @State private var protein: Double?
    @State private var carbs: Double?
    @State private var fat: Double?

    private static let kcalRange = 1.0...5_000
    private static let gramsRange = 0.0...500
    private static let nameLimit = 60

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var isValid: Bool {
        guard !trimmedName.isEmpty, let kcal, Self.kcalRange.contains(kcal) else { return false }
        return [protein, carbs, fat].allSatisfy { ($0 ?? 0) >= Self.gramsRange.lowerBound && ($0 ?? 0) <= Self.gramsRange.upperBound }
    }

    /// Calories the typed macros add up to, offered when the calorie field is empty.
    private var macroCalories: Int {
        Int(((protein ?? 0) * 4 + (carbs ?? 0) * 4 + (fat ?? 0) * 9).rounded())
    }

    private var isEditing: Bool {
        if case .edit = route { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    PillSegment(items: MealSlot.allCases.map { (value: $0, title: $0.title) }, selection: $slot)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("Name")
                            .font(Theme.Typeface.column)
                            .foregroundStyle(Theme.ink)
                        TextField("Oats with berries", text: $name)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .textInputAutocapitalization(.sentences)
                            .submitLabel(.next)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .frame(minHeight: Theme.Size.fieldHeight)
                            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
                            .onChange(of: name) { _, new in
                                if new.count > Self.nameLimit { name = String(new.prefix(Self.nameLimit)) }
                            }
                    }
                    MealNumberField(title: "Calories", unit: "kcal", value: $kcal, range: Self.kcalRange)
                    if kcal == nil && macroCalories > 0 {
                        Button {
                            kcal = Double(macroCalories)
                        } label: {
                            Label("Use \(macroCalories) kcal from the macros", systemImage: "wand.and.stars")
                                .font(Theme.Typeface.label)
                                .foregroundStyle(Theme.accent)
                                .frame(minHeight: Theme.Size.tapTarget)
                        }
                        .buttonStyle(PressStyle())
                        .transition(.opacity)
                    }
                    HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                        MealNumberField(title: "Protein", unit: "g", value: $protein, range: Self.gramsRange, tint: Theme.protein)
                        MealNumberField(title: "Carbs", unit: "g", value: $carbs, range: Self.gramsRange, tint: Theme.carbs)
                        MealNumberField(title: "Fat", unit: "g", value: $fat, range: Self.gramsRange, tint: Theme.fat)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
                .animation(Motion.quick, value: kcal == nil && macroCalories > 0)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                ActionDock(note: isValid ? nil : "Add a name and the calories to save.", title: isEditing ? "Save changes" : "Save meal",
                           isEnabled: isValid, action: save)
            }
            .navigationTitle(isEditing ? "Edit meal" : "Add meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        switch route {
        case .new(let preset):
            slot = preset
        case .edit(let meal):
            slot = meal.mealSlot
            name = meal.name
            kcal = Double(meal.kcal)
            protein = meal.proteinG
            carbs = meal.carbsG
            fat = meal.fatG
        }
    }

    private func save() {
        guard isValid, let kcal else { return }
        switch route {
        case .new:
            let meal = Meal(date: Self.timestamp(on: day), slot: slot, name: trimmedName, kcal: Int(kcal.rounded()),
                            proteinG: protein ?? 0, carbsG: carbs ?? 0, fatG: fat ?? 0)
            context.insert(meal)
        case .edit(let meal):
            meal.slot = slot.rawValue
            meal.name = trimmedName
            meal.kcal = Int(kcal.rounded())
            meal.proteinG = protein ?? 0
            meal.carbsG = carbs ?? 0
            meal.fatG = fat ?? 0
        }
        try? context.save()
        onSave()
        dismiss()
    }

    /// Now when the tab shows today; otherwise that day at the current time of day.
    private static func timestamp(on day: Date) -> Date {
        guard DateMath.daysAgo(day) > 0 else { return .now }
        let calendar = DateMath.calendar
        let parts = calendar.dateComponents([.hour, .minute], from: .now)
        return calendar.date(bySettingHour: parts.hour ?? 12, minute: parts.minute ?? 0, second: 0, of: day) ?? day
    }
}
