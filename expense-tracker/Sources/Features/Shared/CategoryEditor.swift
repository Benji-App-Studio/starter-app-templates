import SwiftData
import SwiftUI

/// A new category or an old one: its envelope in the chosen colour, the name, what goes in each
/// period, eight colours and an icon.
struct CategoryEditor: View {
    let category: Category?
    let kind: CategoryKind
    /// A name to start with, such as what was typed in the search field.
    var name = ""
    /// The first run sets the budgets on a page of its own.
    var asksBudget = true
    var saved: (Category) -> Void = { _ in }

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Category.order) private var categories: [Category]
    @State private var typed = ""
    @State private var symbol = "tag"
    @State private var colorIndex = 0
    @State private var limitText = ""
    @State private var iconQuery = ""
    @State private var confirmsDelete = false
    @State private var loaded = false
    @FocusState private var naming: Bool

    private var trimmed: String { typed.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var tint: Color { Theme.color(colorIndex) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    preview
                    VStack(spacing: 0) {
                        TextField("Name", text: $typed, prompt: Text("Name").foregroundStyle(Theme.secondary))
                            .focused($naming)
                            .submitLabel(.done)
                            .frame(minHeight: Theme.Size.row)
                        if kind == .expense, asksBudget {
                            RowRule()
                            Row(title: "Budget \(model.frequency.each)") {
                                AmountField(label: "Budget", text: $limitText)
                            }
                        }
                    }
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .rowsCard()
                    if kind == .expense, asksBudget {
                        Text("With a budget it is an envelope on the first page. Leave it empty to only count what you spend.")
                            .font(Theme.Typeface.footnote)
                            .foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, -Theme.Spacing.sm)
                    }
                    colors
                    icons
                    if category != nil {
                        QuietButton(title: "Delete this category", color: Theme.over) { confirmsDelete = true }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollDismissesKeyboard(.immediately)
            .sheetBar(category == nil ? "New category" : "Change category", canSave: !trimmed.isEmpty, save: save) { dismiss() }
            .alert("Delete \(category?.name ?? "this category")?", isPresented: $confirmsDelete) {
                Button("Delete", role: .destructive, action: delete)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Its entries stay, without a category.")
            }
        }
        .onAppear(perform: load)
        .sensoryFeedback(.selection, trigger: colorIndex) { _, _ in model.haptics }
        .sensoryFeedback(.selection, trigger: symbol) { _, _ in model.haptics }
    }

    private var preview: some View {
        EnvelopeView(tint: tint, level: 0.7)
            .overlay(alignment: .bottom) {
                Image(systemName: symbol)
                    .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(reduceMotion ? .opacity : .symbolEffect(.replace))
                    .padding(.bottom, 22)
            }
            .frame(width: 140)
            .frame(maxWidth: .infinity)
            .animation(Motion.quick, value: colorIndex)
            .animation(Motion.quick, value: symbol)
            .accessibilityHidden(true)
    }

    private var colors: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            GroupTitle("Color")
            HStack(spacing: 0) {
                ForEach(Theme.categoryColors.indices, id: \.self) { index in
                    Button { colorIndex = index } label: {
                        Circle()
                            .fill(Theme.color(index))
                            .frame(width: 28, height: 28)
                            .overlay {
                                if colorIndex == index {
                                    Circle().strokeBorder(Theme.ink, lineWidth: 2).padding(-4)
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(Theme.colorNames[index])
                    .accessibilityAddTraits(colorIndex == index ? .isSelected : [])
                }
            }
            .card(padding: Theme.Spacing.xs)
        }
    }

    private var icons: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            GroupTitle("Icon")
            SearchField(prompt: "Search icons", text: $iconQuery)
            let found = CategorySymbols.search(iconQuery)
            if found.isEmpty {
                Text("No icon for “\(iconQuery)”.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 6), spacing: Theme.Spacing.xs) {
                    ForEach(found, id: \.symbol) { option in
                        Button { symbol = option.symbol } label: {
                            Image(systemName: option.symbol)
                                .font(.system(size: 20))
                                .foregroundStyle(Theme.ink)
                                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                                .background(symbol == option.symbol ? tint.opacity(0.28) : .clear, in: .circle)
                                .frame(maxWidth: .infinity)
                                .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel(option.words)
                        .accessibilityAddTraits(symbol == option.symbol ? .isSelected : [])
                    }
                }
                .card(padding: Theme.Spacing.xs)
            }
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        if let category {
            typed = category.name
            symbol = category.symbol
            colorIndex = category.colorIndex
            limitText = Money.editable(category.limit, decimals: true)
        } else {
            typed = name
            colorIndex = categories.count % Theme.categoryColors.count
            naming = true
        }
    }

    private func save() {
        guard !trimmed.isEmpty else { return }
        let target: Category
        if let category {
            target = category
        } else {
            target = Category(name: trimmed, symbol: symbol, colorIndex: colorIndex,
                              order: (categories.map(\.order).max() ?? 0) + 1, kind: kind)
            context.insert(target)
        }
        target.name = trimmed
        target.symbol = symbol
        target.colorIndex = colorIndex
        if kind == .expense, asksBudget {
            // An envelope that holds nothing on purpose stays one; only an emptied field takes it away.
            target.limit = Money.parse(limitText) ?? (target.limit == 0 ? 0 : nil)
        }
        try? context.save()
        saved(target)
        dismiss()
    }

    private func delete() {
        dismiss()
        if let category { LedgerStore.delete(category, in: context) }
    }
}
