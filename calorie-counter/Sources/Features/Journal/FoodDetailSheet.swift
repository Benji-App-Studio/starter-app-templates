import SwiftData
import SwiftUI

/// One food: portion, live calories, the macro rings, and micronutrients behind the subscription.
struct FoodDetailSheet: View {
    let food: Food
    let meal: Meal
    let day: Int
    let onAdded: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var servings = 1.0
    @State private var showsUpsell = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(Int((Double(food.calories) * servings).rounded()), format: .number)
                            .font(Theme.Typeface.bigNumber)
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText())
                        Text("Cal")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    Stepper(value: $servings, in: 0.5...10, step: 0.5) {
                        Text("\(servings.formatted()) × \(food.serving)")
                            .font(Theme.Typeface.bodyBold)
                            .foregroundStyle(Theme.ink)
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.field))
                    MacroRingRow(count: 3) {
                        MacroRing(label: "Carbs", grams: Int(food.carbs * servings), color: Theme.carbs)
                        MacroRing(label: "Protein", grams: Int(food.protein * servings), color: Theme.protein)
                        MacroRing(label: "Fat", grams: Int(food.fat * servings), color: Theme.fat)
                    }
                    VStack(spacing: 0) {
                        ForEach(["Sugars", "Saturated fat", "Sodium", "Potassium"], id: \.self) { name in
                            HStack {
                                Text(name)
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.body)
                                Spacer()
                                if model.entitled {
                                    Text("Not in the built-in list")
                                        .font(Theme.Typeface.footnote)
                                        .foregroundStyle(Theme.muted)
                                } else {
                                    Button("Unlock") { showsUpsell = true }
                                        .font(Theme.Typeface.callout.weight(.semibold))
                                        .foregroundStyle(Theme.ink)
                                        .buttonStyle(PillButtonStyle(fill: Theme.sunny, horizontalPadding: Theme.Spacing.sm,
                                                                     minHeight: 36))
                                }
                            }
                            .frame(minHeight: Theme.Size.target)
                            Divider()
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .safeAreaInset(edge: .bottom) {
                Button("Add to \(meal.label)") {
                    context.insert(FoodLog(day: day, meal: meal, name: food.name, servings: servings,
                                           calories: Int((Double(food.calories) * servings).rounded()),
                                           protein: food.protein * servings, carbs: food.carbs * servings, fat: food.fat * servings))
                    dismiss()
                    onAdded()
                }
                .buttonStyle(.primary)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
            }
            .navigationTitle(food.name)
            .sensoryFeedback(trigger: servings) { old, new in new > old ? .increase : .decrease }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .sheet(isPresented: $showsUpsell) { UpsellSheet() }
        }
    }
}
