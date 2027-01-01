import SwiftUI

/// Lessons, the week, and recipes. What is free stands first and everything locked says so.
struct CoachView: View {
    let today: Int
    @Environment(AppModel.self) private var model
    @State private var lesson: Lesson?
    @State private var recipe: Recipe?
    @State private var showsAll = false
    @State private var lock: PremiumLock?

    private var lessons: [Lesson] { Lesson.ordered(for: model.answers) }

    /// The first unread lesson that can be opened, or the first locked one when those are done.
    private var next: Lesson? {
        let unread = lessons.filter { !model.readLessons.contains($0.id) }
        return unread.first { isOpen($0) } ?? unread.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Coach").font(Theme.Typeface.hero).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                if let next { NextLessonCard(lesson: next, read: model.readLessons.count, isLocked: !isOpen(next)) { open(next) } }
                allLessons
                WeekCard(today: today) { lock = .week }
                recipes
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
        }
        .scrollIndicators(.hidden)
        .tabPage()
        .sheet(item: $lesson) { LessonSheet(lesson: $0) }
        .sheet(item: $recipe) { RecipeSheet(recipe: $0, today: today) }
        .paywall($lock)
    }

    private func isOpen(_ lesson: Lesson) -> Bool { model.entitled || !lesson.isPremium }

    private func open(_ lesson: Lesson) {
        if isOpen(lesson) { self.lesson = lesson } else { lock = .lesson }
    }

    private var allLessons: some View {
        let rest = lessons.filter { $0.id != next?.id }
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(text: "All lessons")
            VStack(spacing: 0) {
                ForEach(showsAll ? rest : Array(rest.prefix(4))) { lesson in
                    if lesson.id != rest.first?.id { RowLine().padding(.leading, 60) }
                    LessonRow(lesson: lesson, isRead: model.readLessons.contains(lesson.id), isLocked: !isOpen(lesson)) { open(lesson) }
                }
                if !showsAll {
                    RowLine()
                    Button("Show all \(lessons.count)") { withAnimation(Motion.step) { showsAll = true } }
                        .font(Theme.Typeface.calloutStrong)
                        .foregroundStyle(Theme.accentInk)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .contentShape(.rect)
                }
            }
            .card(padding: 0)
            .clipShape(.rect(cornerRadius: Theme.Radius.card, style: .continuous))
        }
    }

    private var recipes: some View {
        let fitting = Recipe.fitting(model.answers.avoids)
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(text: "Plates to cook")
            if fitting.count < Recipe.all.count {
                Text("Only what fits your answers.").font(Theme.Typeface.callout).foregroundStyle(Theme.body)
            }
            ForEach(fitting) { recipe in
                let isLocked = recipe.isPremium && !model.entitled
                RecipeRow(recipe: recipe, isLocked: isLocked) {
                    if isLocked { lock = .recipe } else { self.recipe = recipe }
                }
            }
        }
    }
}

/// The heading of a group on a page.
struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.heading)
            .foregroundStyle(Theme.ink)
            .accessibilityAddTraits(.isHeader)
    }
}
