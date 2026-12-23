import SwiftUI

/// Saved exercises and routines.
struct FavoritesView: View {
    var showsDone = false
    @Environment(Profile.self) private var profile
    @Environment(\.dismiss) private var dismiss
    @State private var plan: SessionPlan?

    var body: some View {
        let exercises = profile.favorites.compactMap(Catalog.exercise)
        let routines = profile.favorites.compactMap(Catalog.routine)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                if exercises.isEmpty && routines.isEmpty {
                    ContentUnavailableView("No favorites yet", systemImage: "heart",
                                           description: Text("Tap the heart on any exercise or routine to keep it here."))
                        .padding(.top, Theme.Spacing.section)
                }
                if !exercises.isEmpty {
                    SectionHeader(title: "Exercises")
                    ForEach(exercises) { exercise in
                        ExerciseRow(exercise: exercise) {
                            plan = .exercise(exercise, minutes: profile.dailyMinutes)
                        }
                    }
                }
                if !routines.isEmpty {
                    SectionHeader(title: "Routines")
                    ForEach(routines) { routine in
                        ArtTile(title: routine.name, subtitle: Formats.minutes(routine.minutes),
                                category: routine.category, favoriteID: routine.id, height: 110) {
                            plan = .routine(routine)
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.step, value: profile.favorites)
        }
        .background(PageBackground())
        .navigationTitle("Favorites")
        .toolbar {
            if showsDone {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .sessionCover($plan)
    }
}
