import SwiftUI

/// The amount of one food, with the bite it takes out of the day.
struct FoodDetailView: View {
    let food: Food
    /// Calories already eaten on that day without this food.
    let eaten: Int
    let button: String
    /// Set for a food that is in the log already.
    let onRemove: (() -> Void)?
    let onSave: (Double) -> Void
    @State private var servings: Double
    @State private var lock: PremiumLock?
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(food: Food, servings: Double, eaten: Int, button: String, onRemove: (() -> Void)? = nil, onSave: @escaping (Double) -> Void) {
        self.food = food
        self.eaten = eaten
        self.button = button
        self.onRemove = onRemove
        self.onSave = onSave
        _servings = State(initialValue: servings)
    }

    private var calories: Int { food.calories(for: servings) }
    private var goal: Double { Double(max(model.dailyTarget, 1)) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                HStack(spacing: Theme.Spacing.md) {
                    DonutView(look: DonutLook(eaten: min(Double(eaten + calories) / goal, 1), mix: model.sprinkles))
                        .frame(width: 104, height: 104)
                        .padding(11)
                        .background { Plate(crumbs: 0) }
                        .animation(Motion.reduced(Motion.bite, reduceMotion), value: servings)
                    VStack(alignment: .leading, spacing: 0) {
                        CountingNumber(calories)
                            .font(Theme.Typeface.bigNumber)
                            .foregroundStyle(Theme.ink)
                            .animation(Motion.reduced(.easeOut(duration: 0.3), reduceMotion), value: calories)
                        Text("calories").font(Theme.Typeface.body).foregroundStyle(Theme.body)
                        Text("\(Int((Double(calories) / goal * 100).rounded()))% of your day")
                            .font(Theme.Typeface.footnote)
                            .foregroundStyle(Theme.muted)
                            .padding(.top, Theme.Spacing.xxs)
                    }
                    .accessibilityElement(children: .combine)
                }
                .card()
                VStack(spacing: Theme.Spacing.sm) {
                    AmountStepper(text: Units.number(servings), name: "Servings", canLess: servings > 0.25, canMore: servings < 20,
                                  onLess: { servings -= 0.25 }, onMore: { servings += 0.25 })
                    Text("× \(food.serving)").font(Theme.Typeface.body).foregroundStyle(Theme.body)
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach([0.5, 1, 1.5, 2], id: \.self) { amount in
                            Button { servings = amount } label: {
                                Text(Units.number(amount)).lineLimit(1).fixedSize().frame(maxWidth: .infinity)
                            }
                            .buttonStyle(ChipButtonStyle(isStrong: servings == amount))
                            .accessibilityLabel("\(Units.number(amount)) servings")
                        }
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
                .card()
                VStack(spacing: Theme.Spacing.sm) {
                    value("Carbs", food.carbs, Theme.carbs)
                    value("Protein", food.protein, Theme.protein)
                    value("Fat", food.fat, Theme.fat)
                    RowLine()
                    more
                }
                .card()
                if food.nutrients != nil {
                    Text("Typical values. Brands and recipes differ.")
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.muted)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
        }
        .background { Theme.page.ignoresSafeArea() }
        .footBar {
            Button(button) { onSave(servings) }.buttonStyle(.primary)
            if let onRemove {
                Button("Take it back", action: onRemove)
                    .font(Theme.Typeface.calloutStrong)
                    .foregroundStyle(Theme.alert)
                    .frame(minHeight: Theme.Size.target)
            }
        }
        .navigationTitle(food.name)
        .navigationBarTitleDisplayMode(.inline)
        .paywall($lock)
    }

    @ViewBuilder private var more: some View {
        if let known = food.nutrients {
            if model.entitled {
                value("Fibre", known.fiber, Theme.fiber)
                value("Sugars", known.sugars, nil)
                value("Saturated fat", known.saturatedFat, nil)
                value("Salt", known.sodium * 2.54 / 1000, nil)
            } else {
                Button { lock = .nutrients } label: {
                    HStack {
                        Text("Fibre, sugars, fat and salt").font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                        Spacer()
                        Image(systemName: "lock.fill").font(.footnote).foregroundStyle(Theme.muted)
                    }
                    .frame(minHeight: Theme.Size.target)
                    .contentShape(.rect)
                }
                .buttonStyle(.press)
                .accessibilityValue("Premium")
            }
        } else {
            Text("You typed this food, so fibre, sugars and salt are not known.")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func value(_ name: String, _ grams: Double, _ color: Color?) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            if let color { Circle().fill(color).frame(width: 10, height: 10) }
            Text(name).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
            Spacer()
            Text("\(Units.number(grams * servings)) g").font(Theme.Typeface.strong.monospacedDigit()).foregroundStyle(Theme.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
