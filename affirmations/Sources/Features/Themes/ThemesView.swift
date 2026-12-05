import SwiftData
import SwiftUI

/// The themes sheet: filter chips, theme mixes, then every theme as a small card.
/// Picking one dresses the feed at once. Premium themes open the paywall.
struct ThemesView: View {
    @Environment(AppModel.self) private var model
    @Environment(FeedSettings.self) private var settings
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CustomTheme.createdAt, order: .reverse) private var custom: [CustomTheme]
    @State private var filter = ThemeFilter.all
    @State private var createsTheme = false
    @State private var editing: CustomTheme?
    @State private var showsPaywall = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 3)
    private var choice: ThemeChoice { settings.themeChoice }

    private var themes: [CardTheme] {
        switch filter {
        case .all: ThemeCatalog.all
        case .tag(let tag): ThemeCatalog.all.filter { $0.tags.contains(tag) }
        case .recent:
            settings.state.recentThemes.compactMap { raw -> CardTheme? in
                guard case .theme(let id)? = ThemeChoice(rawValue: raw) else { return nil }
                return ThemeCatalog.theme(id: id)
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                SheetHeader(title: "Themes", leading: .close { dismiss() })
                    .padding(.horizontal, Theme.Spacing.gutter)

                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) {
                        FilterChip(title: "Create", symbol: "plus", isSelected: false, action: create)
                        ForEach(ThemeFilter.allCases) { item in
                            FilterChip(title: item.title, isSelected: filter == item) { filter = item }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.xxs)
                }
                .scrollIndicators(.hidden)

                if filter == .all {
                    section("Theme mixes") {
                        ScrollView(.horizontal) {
                            HStack(spacing: Theme.Spacing.sm) {
                                ForEach(ThemeCatalog.mixes) { mix in
                                    ThemeMixCard(mix: mix, isSelected: choice == .mix(mix.id), isLocked: !model.entitled) {
                                        apply(.mix(mix.id), free: false)
                                    }
                                }
                            }
                            .padding(.horizontal, Theme.Spacing.gutter)
                        }
                        .scrollIndicators(.hidden)
                    }
                    if !custom.isEmpty {
                        section("Made by you") {
                            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                                ForEach(custom) { theme in
                                    ThemeTile(theme: theme.cardTheme, isSelected: choice == .custom(theme.id.uuidString), isLocked: !model.entitled) {
                                        apply(.custom(theme.id.uuidString), free: false)
                                    }
                                    .contextMenu {
                                        Button("Edit", systemImage: "pencil") { editing = theme }
                                        Button("Delete", systemImage: "trash", role: .destructive) { delete(theme) }
                                    }
                                }
                            }
                            .padding(.horizontal, Theme.Spacing.gutter)
                        }
                    }
                }

                section(filter == .all ? "For you" : filter.title) {
                    if themes.isEmpty {
                        ContentUnavailableView("No recent themes", systemImage: "clock", description: Text("Themes you pick show up here."))
                            .frame(maxWidth: .infinity)
                    } else {
                        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                            ForEach(themes) { theme in
                                ThemeTile(theme: theme, isSelected: choice == .theme(theme.id), isLocked: !theme.isFree && !model.entitled) {
                                    apply(.theme(theme.id), free: theme.isFree)
                                }
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    }
                }
            }
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .presentationDragIndicator(.visible)
        .sheet(isPresented: $createsTheme) { ThemeEditorView(existing: nil) }
        .sheet(item: $editing) { theme in ThemeEditorView(existing: theme) }
        .paywallSheet(isPresented: $showsPaywall)
        .sensoryFeedback(.selection, trigger: settings.state.themeChoice)
        .sensoryFeedback(.selection, trigger: filter)
        .animation(Motion.quick, value: filter)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.gutter)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func apply(_ choice: ThemeChoice, free: Bool) {
        guard free || model.entitled else {
            showsPaywall = true
            return
        }
        settings.choose(choice)
        dismiss()
    }

    private func create() {
        if model.entitled { createsTheme = true } else { showsPaywall = true }
    }

    private func delete(_ theme: CustomTheme) {
        if choice == .custom(theme.id.uuidString) {
            settings.choose(.theme(ThemeCatalog.defaultID))
        }
        context.delete(theme)
    }
}
