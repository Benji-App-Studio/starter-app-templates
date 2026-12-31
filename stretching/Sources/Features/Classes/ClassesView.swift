import SwiftData
import SwiftUI

/// The class library: your favorites, then the category cards. With filters on, a list of the
/// classes that match.
struct ClassesView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \FavoriteClass.addedAt, order: .reverse) private var favorites: [FavoriteClass]
    @State private var filter = ClassFilter()
    @State private var showsFilters = false

    private var filtered: [StretchClass] { Catalog.classes.filter { filter.matches($0, level: model.level) } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                if filter.isActive {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        HStack {
                            Text(filtered.count == 1 ? "1 class found" : "\(filtered.count) classes found")
                                .font(Theme.Typeface.section)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Button { filter = ClassFilter() } label: {
                                Text("Clear")
                                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                                    .contentShape(.rect)
                            }
                            .font(Theme.Typeface.callout.weight(.semibold))
                        }
                        if filtered.isEmpty {
                            ContentUnavailableView("No classes match", systemImage: "line.3.horizontal.decrease.circle",
                                                   description: Text("Try fewer filters, or clear them to see everything."))
                        }
                        if !filtered.isEmpty {
                            ClassList(classes: filtered, source: "filtered")
                        }
                    }
                } else {
                    let favoriteClasses = favorites.compactMap { Catalog.stretchClass($0.classID) }
                    if favoriteClasses.count == 1 {
                        // One card in a row would leave the rest of the row empty.
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionHeader(title: "Favorites")
                            ClassList(classes: favoriteClasses, source: "Favorites")
                        }
                    } else if !favoriteClasses.isEmpty {
                        ClassStrip(title: "Favorites", classes: favoriteClasses)
                    }
                    VStack(spacing: Theme.Spacing.md) {
                        ForEach(ClassCategory.allCases) { category in
                            NavigationLink(value: category) {
                                CategoryCard(category: category)
                            }
                            .buttonStyle(PressStyle())
                            .zoomSource(category.id)
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.step, value: filter)
        }
        .navigationTitle("Classes")
        .toolbarTitleDisplayMode(.inlineLarge)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showsFilters = true } label: {
                    if filter.isActive {
                        Text("\(filter.count) on").font(Theme.Typeface.callout.weight(.semibold))
                    } else {
                        Image(systemName: "line.3.horizontal.decrease")
                    }
                }
                .accessibilityLabel(filter.isActive ? "Filters, \(filter.count) on" : "Filters")
            }
        }
        .sheet(isPresented: $showsFilters) {
            FiltersSheet(filter: $filter)
        }
    }
}
