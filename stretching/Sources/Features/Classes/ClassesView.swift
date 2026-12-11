import SwiftData
import SwiftUI

/// The class library: your favorites, then the category cards. With filters on, a list of the
/// classes that match.
struct ClassesView: View {
    @Query(sort: \FavoriteClass.addedAt, order: .reverse) private var favorites: [FavoriteClass]
    @State private var filter = ClassFilter()
    @State private var showsFilters = false

    private var filtered: [StretchClass] { Catalog.classes.filter(filter.matches) }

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
                        ForEach(filtered) { item in
                            ClassRow(item: item, showsSchedule: true)
                        }
                    }
                } else {
                    let favoriteClasses = favorites.compactMap { Catalog.stretchClass($0.classID) }
                    if !favoriteClasses.isEmpty {
                        ClassStrip(title: "Favorites", classes: favoriteClasses)
                    }
                    VStack(spacing: Theme.Spacing.md) {
                        ForEach(ClassCategory.allCases) { category in
                            NavigationLink(value: category) {
                                CategoryCard(category: category)
                            }
                            .buttonStyle(PressStyle())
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
        .safeAreaInset(edge: .top, alignment: .trailing) {
            Button { showsFilters = true } label: {
                Label(filter.isActive ? "Filters (\(filter.count))" : "Filters", systemImage: "line.3.horizontal.decrease")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(filter.isActive ? Theme.onAccent : Theme.accent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(filter.isActive ? Theme.accent : Theme.accentSoft, in: .capsule)
                    .contentTransition(.numericText())
            }
            .buttonStyle(PressStyle())
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .sheet(isPresented: $showsFilters) {
            FiltersSheet(filter: $filter)
        }
    }
}
