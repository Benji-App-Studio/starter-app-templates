import SwiftUI

/// The library: search, filter by feeling, every exercise as an art tile, and the routines.
struct ExploreView: View {
    @Environment(Profile.self) private var profile
    @State private var query = ""
    @State private var filter: Category?
    @State private var plan: SessionPlan?

    private var exercises: [Exercise] {
        Catalog.exercises.filter { exercise in
            (filter == nil || exercise.category == filter) && matches(exercise.name + " " + exercise.category.title)
        }
    }

    private var routines: [Routine] {
        Catalog.routines.filter { routine in
            (filter == nil || routine.category == filter) && matches(routine.name + " " + routine.category.title)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    chips
                    if exercises.isEmpty && routines.isEmpty {
                        ContentUnavailableView.search(text: query)
                            .padding(.top, Theme.Spacing.section)
                    }
                    if !routines.isEmpty {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionHeader(title: "Routines")
                            ForEach(routines) { routine in
                                ArtTile(title: routine.name,
                                        subtitle: "\(Formats.minutes(routine.minutes)) · \(routine.blurb)",
                                        category: routine.category, favoriteID: routine.id, height: 120) {
                                    plan = .routine(routine)
                                }
                            }
                        }
                    }
                    if !exercises.isEmpty {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionHeader(title: "Breathing exercises")
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: Theme.Spacing.sm)],
                                      spacing: Theme.Spacing.sm) {
                                ForEach(exercises) { exercise in
                                    ArtTile(title: exercise.name, subtitle: exercise.patternText,
                                            category: exercise.category, favoriteID: exercise.id, height: 180) {
                                        plan = .exercise(exercise, minutes: profile.dailyMinutes)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.step, value: filter)
            }
            .background(PageBackground())
            .navigationTitle("Explore")
            .searchable(text: $query, prompt: "Exercises and routines")
            .sessionCover($plan)
            .sensoryFeedback(.selection, trigger: filter)
        }
    }

    private var chips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                FilterChip(title: "All", isSelected: filter == nil) { filter = nil }
                ForEach(Category.allCases) { category in
                    FilterChip(title: category.title, symbol: category.symbol, isSelected: filter == category) {
                        filter = filter == category ? nil : category
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    private func matches(_ text: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespaces)
        return q.isEmpty || text.localizedCaseInsensitiveContains(q)
    }
}
