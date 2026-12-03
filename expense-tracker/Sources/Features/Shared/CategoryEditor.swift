import SwiftData
import SwiftUI

/// New and Edit Category: a large watercolour blob with the icon, the name, eight watercolour
/// colours and a searchable icon grid. Editing adds Delete.
struct CategoryEditor: View {
    let category: Category?
    let kind: CategoryKind
    var saved: (Category) -> Void = { _ in }

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.order) private var categories: [Category]
    @State private var name = ""
    @State private var symbol = "tag"
    @State private var colorIndex = 0
    @State private var chosenKind = CategoryKind.expense
    @State private var iconQuery = ""
    @State private var confirmsDelete = false
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    ZStack {
                        Image(decorative: "WashBlot")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(Theme.color(colorIndex).opacity(0.6))
                        Image(systemName: symbol)
                            .font(.system(size: 44, weight: .regular))
                            .foregroundStyle(Theme.ink.opacity(0.85))
                    }
                    .frame(width: Theme.Size.blob, height: Theme.Size.blob)
                    .frame(maxWidth: .infinity)
                    .animation(Motion.quick, value: colorIndex)
                    .accessibilityHidden(true)

                    TextField("Category name", text: $name)
                        .font(Theme.Typeface.title3)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.button)
                        .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.field, style: .continuous))

                    if category == nil {
                        Picker("Type", selection: $chosenKind) {
                            ForEach(CategoryKind.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.segmented)
                    }

                    CaptionText("Color")
                    HStack(spacing: 0) {
                        ForEach(Theme.categoryColors.indices, id: \.self) { index in
                            Button { colorIndex = index } label: {
                                Image(decorative: "WashBlot")
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundStyle(Theme.color(index))
                                    .padding(4)
                                    .overlay {
                                        if colorIndex == index {
                                            Image(systemName: "checkmark")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(.white)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, minHeight: Theme.Size.swatch)
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel("Colour \(index + 1)")
                            .accessibilityAddTraits(colorIndex == index ? .isSelected : [])
                        }
                    }

                    CaptionText("Icon")
                    SearchField(prompt: "Search icons", text: $iconQuery)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 6), spacing: Theme.Spacing.xs) {
                        ForEach(CategorySymbols.search(iconQuery), id: \.self) { option in
                            Button { symbol = option } label: {
                                Image(systemName: option)
                                    .font(.system(size: 20))
                                    .foregroundStyle(symbol == option ? Theme.color(colorIndex) : Theme.ink)
                                    .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                                    .background(symbol == option ? Theme.color(colorIndex).opacity(0.15) : Theme.fill,
                                                in: .rect(cornerRadius: Theme.Radius.field, style: .continuous))
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel(option.replacingOccurrences(of: ".", with: " "))
                        }
                    }

                    if category != nil {
                        Button("Delete category", role: .destructive) { confirmsDelete = true }
                            .foregroundStyle(Theme.over)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollDismissesKeyboard(.interactively)
            .sheetBar(category == nil ? "New category" : "Edit category") { dismiss() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .confirmationDialog("Delete \(category?.name ?? "category")?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: delete)
            } message: {
                Text("Its transactions stay, without a category.")
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        chosenKind = kind
        if let category {
            name = category.name
            symbol = category.symbol
            colorIndex = category.colorIndex
        } else {
            colorIndex = categories.count % Theme.categoryColors.count
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        let target: Category
        if let category {
            target = category
        } else {
            target = Category(name: trimmed, symbol: symbol, colorIndex: colorIndex,
                              order: (categories.map(\.order).max() ?? 0) + 1, kind: chosenKind)
            context.insert(target)
        }
        target.name = trimmed
        target.symbol = symbol
        target.colorIndex = colorIndex
        try? context.save()
        if target.kind == kind { saved(target) }
        dismiss()
    }

    private func delete() {
        if let category { context.delete(category) }
        try? context.save()
        dismiss()
    }
}
