import SwiftData
import SwiftUI

/// The food search. A tap on the plus logs one serving and the sheet stays open, so a whole meal goes in
/// at once; a tap on the row opens the amount.
struct AddFoodSheet: View {
    enum Shelf: String, CaseIterable {
        case recent = "Recent", mine = "My foods", all = "All foods"
    }

    let day: Int
    @State var meal: Meal
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \SavedFood.createdAt, order: .reverse) private var saved: [SavedFood]
    @Query private var logs: [FoodLog]
    @State private var query = ""
    @State private var shelf = Shelf.recent
    @State private var recent: [Repeat] = []
    @State private var open: Repeat?
    @State private var makesFood = false
    @State private var added: [FoodLog] = []
    @FocusState private var isSearching: Bool

    init(meal: Meal, day: Int) {
        self.day = day
        _meal = State(initialValue: meal)
        _logs = Query(filter: #Predicate { $0.day == day })
    }

    private var eaten: Int { logs.reduce(0) { $0 + $1.calories } }

    private var results: [Repeat] {
        let text = query.trimmingCharacters(in: .whitespaces)
        if !text.isEmpty {
            let mine = saved.map(\.food).filter { $0.name.localizedStandardContains(text) }
            let found = mine + FoodCatalog.search(text, avoiding: model.answers.avoids)
            // What this person really eats stands before the rest.
            let known = Set(recent.map(\.food.name))
            return (found.filter { known.contains($0.name) } + found.filter { !known.contains($0.name) }).map { item(for: $0) }
        }
        return switch shelf {
        case .recent: recent
        case .mine: saved.map { item(for: $0.food) }
        case .all: FoodCatalog.search("", avoiding: model.answers.avoids).map { item(for: $0) }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                let results = results
                if results.isEmpty { empty.listRowSeparator(.hidden).listRowBackground(Color.clear) }
                ForEach(results) { item in
                    FoodRow(item: item, goal: model.dailyTarget, onOpen: { open = item }, onAdd: { log(item.food, item.servings) })
                        .listRowBackground(Theme.card)
                        .listRowSeparatorTint(Theme.hairline)
                        .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.md, bottom: 0, trailing: Theme.Spacing.xs))
                }
                .onDelete(perform: shelf == .mine && query.isEmpty ? { remove($0) } : nil)
            }
            .listStyle(.insetGrouped)
            .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
            .contentMargins(.top, Theme.Spacing.xs, for: .scrollContent)
            .environment(\.defaultMinListRowHeight, 60)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .background { Theme.page.ignoresSafeArea() }
            .safeAreaInset(edge: .top, spacing: 0) { top }
            .footBar {
                if !added.isEmpty {
                    Button("Done, \(added.count.counted("food")) and \(added.reduce(0) { $0 + $1.calories }.formatted()) kcal") { dismiss() }
                        .buttonStyle(.primary)
                }
                Button("Make my own food") { makesFood = true }
                    .font(Theme.Typeface.calloutStrong)
                    .foregroundStyle(Theme.ink)
                    .frame(minHeight: Theme.Size.target)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $open) { item in
                FoodDetailView(food: item.food, servings: item.servings, eaten: eaten, button: "Add to \(meal.label.lowercased())") { servings in
                    log(item.food, servings)
                    open = nil
                }
            }
            .navigationDestination(isPresented: $makesFood) {
                OwnFoodView(name: query) { food, keeps in
                    if keeps { context.insert(food) }
                    log(food.food, 1)
                    query = ""
                    makesFood = false
                }
            }
        }
        .tint(Theme.ink)
        .presentationBackground(Theme.page)
        .presentationCornerRadius(Theme.Radius.sheet)
        .sensoryFeedback(.success, trigger: added.count)
        .onAppear {
            guard recent.isEmpty else { return }
            recent = Repeat.recent(in: context)
            if recent.isEmpty { shelf = .all }
        }
    }

    private var top: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.xs) {
                Menu {
                    Picker("Meal", selection: $meal) { ForEach(Meal.allCases) { Text($0.label).tag($0) } }
                } label: {
                    HStack(spacing: 6) {
                        Text(meal.label).font(Theme.Typeface.title)
                        Image(systemName: "chevron.down").font(.system(.footnote, design: .rounded).weight(.heavy))
                    }
                    .foregroundStyle(Theme.ink)
                    .frame(minHeight: Theme.Size.target)
                    .contentShape(.rect)
                }
                .accessibilityLabel("Meal, \(meal.label)")
                Spacer(minLength: 0)
                RoundButton(title: "Close", symbol: "xmark") { dismiss() }
            }
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "magnifyingglass").foregroundStyle(Theme.muted).accessibilityHidden(true)
                TextField("Search \(FoodCatalog.foods.count) foods", text: $query)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .focused($isSearching)
                if !query.isEmpty {
                    Button("Clear", systemImage: "xmark.circle.fill") { query = "" }
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Theme.muted)
                        .frame(width: 36, height: Theme.Size.target)
                        .contentShape(.rect)
                }
            }
            .padding(.leading, Theme.Spacing.md)
            .padding(.trailing, Theme.Spacing.xs)
            .frame(minHeight: 50)
            .background(Theme.card, in: .capsule)
            if query.isEmpty {
                Picker("Show", selection: $shelf) { ForEach(Shelf.allCases, id: \.self) { Text($0.rawValue) } }
                    .pickerStyle(.segmented)
            }
        }
        .padding(.leading, Theme.Spacing.gutter)
        .padding(.trailing, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Theme.page)
    }

    private var empty: some View {
        VStack(spacing: Theme.Spacing.sm) {
            BerryView(mood: .think, height: 110)
            Text(emptyText)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.body)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.lg)
    }

    private var emptyText: String {
        if !query.isEmpty { return "\"\(query)\" is not in the list. Make it your own food: the numbers are on the pack." }
        return shelf == .mine ? "Foods you make yourself are kept here." : "What you log is here next time, ready for one tap."
    }

    /// With the amount of the last time, if it was logged before.
    private func item(for food: Food) -> Repeat {
        recent.first { $0.food.name == food.name }.map { Repeat(food: food, servings: $0.servings) } ?? Repeat(food: food, servings: 1)
    }

    private func log(_ food: Food, _ servings: Double) {
        let log = FoodLog(day: day, meal: meal, food: food, servings: servings)
        context.insert(log)
        try? context.save()
        withAnimation(Motion.step) { added.append(log) }
    }

    private func remove(_ places: IndexSet) {
        for place in places { context.delete(saved[place]) }
        try? context.save()
    }
}
