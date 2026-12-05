import SwiftData
import SwiftUI

/// The Exercise tab: the seven-day personal programme on top, then everything else the app
/// offers, as in the reference: target areas, courses, gua sha, popular programmes, skincare,
/// activities, recipes and tips. A banner above the tab bar opens "What Is Face Yoga?".
struct ExerciseView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \WorkoutSession.date) private var sessions: [WorkoutSession]
    @State private var path = NavigationPath()
    @State private var lockedTaps = 0

    private var days: [Workout] { ProgramConfig.days(for: model.profile) }
    private var doneIDs: Set<String> { Set(sessions.map(\.workoutID)) }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    ProgramSection(title: "\(model.profile.possessive)\nPersonal Program", days: days, doneIDs: doneIDs,
                                   isLocked: isLocked, onOpen: open)
                    section("Target Area Exercise") {
                        row {
                            ForEach(CatalogConfig.targetAreas) { course in
                                Button { open(course) } label: {
                                    VStack(spacing: Theme.Spacing.xs) {
                                        ArtCircle(name: course.art, size: Theme.Size.targetCircle, tint: course.tint)
                                        Text(course.title)
                                            .font(Theme.Typeface.caption.weight(.medium))
                                            .foregroundStyle(Theme.ink)
                                    }
                                }
                                .buttonStyle(PressStyle())
                            }
                        }
                    }
                    section("Mira's Courses") {
                        row { ForEach(CatalogConfig.signature) { course in FeatureCard(course: course, isLocked: isLocked(course)) { open(course) } } }
                    }
                    section("Gua Sha Massage") {
                        row {
                            CollectionCard(title: ArticlesConfig.guaShaIntro.title, detail: "\(ArticlesConfig.guaShaIntro.articles.count) articles",
                                           symbol: "doc.text.fill", art: ArticlesConfig.guaShaIntro.art, tint: .butter, isLocked: false) {
                                path.append(ArticlesConfig.guaShaIntro)
                            }
                            CollectionCard(title: CatalogConfig.guaShaCourse.title, detail: "\(CatalogConfig.guaShaCourse.lessons.count) lessons",
                                           symbol: "play.fill", art: CatalogConfig.guaShaCourse.art, tint: .blush,
                                           isLocked: isLocked(CatalogConfig.guaShaCourse)) {
                                open(CatalogConfig.guaShaCourse)
                            }
                        }
                    }
                    section("Most Popular Program") {
                        VStack(spacing: Theme.Spacing.sm) {
                            ForEach(CatalogConfig.popular) { course in
                                ProgramRow(course: course, isLocked: isLocked(course)) { open(course) }
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    }
                    section("Skincare Courses") {
                        row {
                            ForEach(ArticlesConfig.skincare) { collection in
                                CollectionCard(title: collection.title, detail: "\(collection.articles.count) lessons", symbol: "doc.text.fill",
                                               art: collection.art, tint: collection.tint, isLocked: false, isWide: true) {
                                    path.append(collection)
                                }
                            }
                        }
                    }
                    section("Recommended Activities") {
                        row {
                            ForEach(CatalogConfig.activities) { workout in
                                ActivityCard(workout: workout, isLocked: isLocked(workout)) { open(workout) }
                            }
                        }
                    }
                    section("Recommended Recipes", action: { path.append(ExerciseRoute.recipes) }) {
                        row {
                            ForEach(RecipesConfig.all) { recipe in
                                RecipeCard(recipe: recipe, isLocked: recipe.isPro && !model.entitled) { open(recipe) }
                            }
                        }
                    }
                    section("Beauty Tips", action: { path.append(ExerciseRoute.tips) }) {
                        row { ForEach(ArticlesConfig.tips) { tip in TipCard(article: tip) { path.append(tip) } } }
                    }
                }
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                IntroBanner { path.append(ArticlesConfig.intro) }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xs)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Workout.self) { WorkoutDetailView(workout: $0) }
            .navigationDestination(for: Course.self) { CourseDetailView(course: $0) }
            .navigationDestination(for: ArticleCollection.self) { ArticleListView(collection: $0) }
            .navigationDestination(for: Article.self) { ArticleView(article: $0) }
            .navigationDestination(for: Recipe.self) { RecipeView(recipe: $0) }
            .navigationDestination(for: ExerciseRoute.self) { route in
                switch route {
                case .recipes: RecipeListView()
                case .tips: TipsListView()
                }
            }
        }
        .sensoryFeedback(.warning, trigger: lockedTaps)
    }

    private func section<Content: View>(_ title: String, action: (() -> Void)? = nil, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: title, actionTitle: action == nil ? nil : "See all", action: action)
                .padding(.horizontal, Theme.Spacing.gutter)
            content()
        }
    }

    private func row<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm, content: content)
                .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
    }

    private func isLocked(_ workout: Workout) -> Bool {
        guard !model.entitled else { return false }
        if let day = days.firstIndex(of: workout) { return day >= ProgramConfig.freeDays }
        return workout.isPro
    }

    private func isLocked(_ course: Course) -> Bool {
        course.isPro && !model.entitled
    }

    private func open(_ workout: Workout) {
        if isLocked(workout) { lock() } else { path.append(workout) }
    }

    private func open(_ course: Course) {
        if isLocked(course) { lock() } else { path.append(course) }
    }

    private func open(_ recipe: Recipe) {
        if recipe.isPro && !model.entitled { lock() } else { path.append(recipe) }
    }

    private func lock() {
        lockedTaps += 1
        model.presentPaywall()
    }
}
