import SwiftUI

/// Every exercise for one feeling, under its art.
struct CategoryView: View {
    let category: Category
    @Environment(Profile.self) private var profile
    @State private var plan: SessionPlan?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Image(decorative: category.art)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                    .accessibilityHidden(true)
                ForEach(Catalog.exercises.filter { $0.category == category }) { exercise in
                    ExerciseRow(exercise: exercise) {
                        plan = .exercise(exercise, minutes: profile.dailyMinutes)
                    }
                }
                ForEach(Catalog.routines.filter { $0.category == category }) { routine in
                    ArtTile(title: routine.name, subtitle: "Routine, \(Formats.minutes(routine.minutes))",
                            category: routine.category, favoriteID: routine.id, height: 120) {
                        plan = .routine(routine)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(PageBackground())
        .navigationTitle(category.title)
        .sessionCover($plan)
    }
}
