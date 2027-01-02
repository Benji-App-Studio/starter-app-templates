import SwiftData
import SwiftUI

/// Whether the kitchen is open, what was eaten, and recipes for the next meal.
struct KitchenView: View {
    let book: FastBook
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(Navigator.self) private var navigator
    @Environment(DayClock.self) private var clock
    @Query(sort: \MealEntry.date) private var meals: [MealEntry]
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    @State private var daysBack = 0

    private var number: Int { clock.today - daysBack }
    private var shown: [MealEntry] { meals.filter { FastCalendar.dayNumber($0.date) == number } }

    var body: some View {
        Page(title: "Kitchen") {
            state
            if model.profile.keepsMeals {
                dayCard
            } else {
                RowCard {
                    Button { withAnimation(Motion.arrive) { Keeps.set("meals", true, in: model) } } label: {
                        SettingRow(symbol: "pencil.line", title: "Write down what you eat", note: "Off. A tap turns it on.", opens: "plus")
                    }
                    .buttonStyle(SinkStyle())
                }
            }
            CardTitle("Recipes").padding(.top, Theme.Spacing.xs)
            RecipeGrid(isPro: model.entitled, onOpen: { navigator.sheet = .recipe($0) }, onLocked: { navigator.askPrice(.recipes) })
        }
        .onChange(of: clock.today) { daysBack = 0 }
    }

    private var state: some View {
        RowCard {
            if let active = book.active, !active.isGoalReached(at: clock.now) {
                SettingRow(symbol: "flame.fill", title: "The candle burns", note: "The kitchen opens \(FastFormat.at(active.goalDate, now: clock.now)).") { EmptyView() }
            } else if book.active != nil {
                SettingRow(symbol: "flame.fill", title: "Your candle burned down", note: "Blow it out on the table before you eat.") { EmptyView() }
            } else {
                SettingRow(symbol: "fork.knife", title: "The kitchen is open", note: "Usual last bite: \(FastFormat.time(preferences.startTime)).") { EmptyView() }
            }
        }
    }

    private var dayCard: some View {
        let energy = BodyMath.dailyEnergy(model.profile, weightKg: weights.first?.kilograms)
        let eaten = shown.reduce(0) { $0 + $1.kilocalories }
        return Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
            HStack(spacing: 0) {
                CardTitle(FastFormat.day(FastCalendar.date(ofDay: number), now: clock.now))
                Spacer(minLength: 0)
                arrow("chevron.left", "Day before", daysBack < 60) { daysBack += 1 }
                arrow("chevron.right", "Next day", daysBack > 0) { daysBack -= 1 }
            }
            if !shown.isEmpty || energy != nil { EnergyBar(eaten: eaten, aim: energy) }
            if shown.isEmpty {
                Text(daysBack == 0 ? "Nothing written down yet." : "Nothing was written down.").font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(shown.enumerated()), id: \.element.persistentModelID) { index, meal in
                        if index > 0 { RowLine(inset: 40) }
                        Button { navigator.sheet = .meal(meal, meal.mealSlot) } label: {
                            SettingRow(symbol: meal.mealSlot.symbol, title: meal.name, note: "\(meal.mealSlot.title), \(FastFormat.time(meal.date))") {
                                Text(meal.kilocalories > 0 ? "\(meal.kilocalories) kcal" : "")
                            }
                        }
                        .buttonStyle(SinkStyle())
                    }
                }
            }
            Button { navigator.sheet = .meal(nil, MealSlot.now(clock.now)) } label: {
                Label("Add a meal", systemImage: "plus")
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.accentInk)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Theme.well, in: .capsule)
                    .contentShape(.capsule)
            }
            .buttonStyle(SinkStyle())
        }
        .animation(Motion.quick, value: daysBack)
    }

    private func arrow(_ symbol: String, _ name: String, _ isOn: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.subheadline.weight(.bold)).foregroundStyle(Theme.ink).frame(width: Theme.Size.hit, height: Theme.Size.hit).contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .disabled(!isOn)
        .opacity(isOn ? 1 : 0.3)
        .accessibilityLabel(name)
    }
}

/// What the person wants to write down: meals, weight, both or neither.
enum Keeps {
    static func set(_ id: String, _ isOn: Bool, in model: AppModel) {
        var all: Set<String> = []
        if model.profile.keepsMeals { all.insert("meals") }
        if model.profile.keepsWeight { all.insert("weight") }
        if isOn { all.insert(id) } else { all.remove(id) }
        model.setAnswer(all.sorted().joined(separator: ","), for: Profile.Key.keeps)
    }
}

/// Energy of the day. Without a number from the body it only counts.
struct EnergyBar: View {
    let eaten: Int
    let aim: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(eaten)").font(Theme.Typeface.title).foregroundStyle(Theme.ink).contentTransition(.numericText(value: Double(eaten)))
                Text(aim.map { "of about \($0) kcal" } ?? "kcal").font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
            }
            if let aim {
                GeometryReader { box in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.well)
                        Capsule().fill(Theme.honey).frame(width: max(8, box.size.width * min(1, Double(eaten) / Double(aim)))).opacity(eaten > 0 ? 1 : 0)
                    }
                }
                .frame(height: 10)
                .accessibilityHidden(true)
            }
        }
        .animation(Motion.amount, value: eaten)
        .accessibilityElement(children: .combine)
    }
}

/// Plates, two beside each other.
struct RecipeGrid: View {
    let isPro: Bool
    let onOpen: (Recipe) -> Void
    let onLocked: () -> Void
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm, alignment: .top), count: textSize.isAccessibilitySize ? 1 : 2)
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            ForEach(RecipesConfig.recipes) { recipe in
                let isLocked = !recipe.isFree && !isPro
                Button { isLocked ? onLocked() : onOpen(recipe) } label: {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Image(recipe.image).resizable().scaledToFit().frame(maxWidth: .infinity).frame(height: 116)
                            .overlay(alignment: .topTrailing) { if isLocked { ProMark() } }
                        Text(recipe.title).font(Theme.Typeface.heading).foregroundStyle(Theme.ink).multilineTextAlignment(.leading)
                            .lineLimit(textSize.isAccessibilitySize ? 6 : 2, reservesSpace: !textSize.isAccessibilitySize)
                        Text("\(recipe.minutes) min, \(recipe.kilocalories) kcal").font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
                    .contentShape(.rect)
                }
                .buttonStyle(SinkStyle())
                .accessibilityElement(children: .combine)
                .accessibilityHint(isLocked ? "Part of Pro" : "")
            }
        }
    }
}

struct ProMark: View {
    var body: some View {
        Text("Pro").font(Theme.Typeface.mark).foregroundStyle(Theme.onHoney)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(Theme.honey, in: .capsule)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
