import SwiftUI

/// Everything you can breathe: your favorites, the sets, and the patterns by kind. A tap puts one on the
/// instrument.
struct PatternsView: View {
    @Environment(AppModel.self) private var model
    @Environment(Profile.self) private var profile

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Patterns").font(Theme.Typeface.display).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                    Text("Up is in, flat is hold, down is out. A wide fold takes longer.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                .padding(.top, Theme.Spacing.xs)
                favorites
                group("Sets", paper: nil) { sets(Catalog.routines) }
                ForEach(Category.allCases) { kind in
                    group(kind.title, paper: kind.paper) { rows(Catalog.exercises.filter { $0.category == kind }) }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .background(Theme.page)
        .dynamicTypeSize(...Theme.pageTypeLimit)
    }

    @ViewBuilder
    private var favorites: some View {
        let breaths = profile.favorites.compactMap { Catalog.exercise($0) }
        let liked = profile.favorites.compactMap { Catalog.routine($0) }
        if !breaths.isEmpty || !liked.isEmpty {
            group("Favorites", paper: nil) {
                rows(breaths)
                if !breaths.isEmpty && !liked.isEmpty { Divider() }
                sets(liked)
            }
            .animation(Motion.step, value: profile.favorites)
        }
    }

    private func rows(_ exercises: [Exercise]) -> some View {
        ForEach(exercises) { exercise in
            ExerciseRow(exercise: exercise) { model.pick(exercise.id) }
            if exercise != exercises.last { Divider() }
        }
    }

    private func sets(_ routines: [Routine]) -> some View {
        ForEach(routines) { routine in
            SetRow(routine: routine) { model.pick(routine.id) }
            if routine != routines.last { Divider() }
        }
    }

    private func group<Content: View>(_ title: String, paper: BellowsPaper?, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xs) {
                if let paper { PaperSwatch(paper: paper, folds: 3).frame(width: 30, height: 20) }
                Text(title).font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0, content: content)
                .card(padding: Theme.Spacing.sm)
        }
    }
}
