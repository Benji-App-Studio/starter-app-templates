import SwiftData
import SwiftUI

/// Home: streak and week, the daily breath with one big Start, routines, exercises for your goals,
/// and a way in by feeling.
struct HomeView: View {
    @Environment(Profile.self) private var profile
    @Query(sort: \BreathSession.date, order: .reverse) private var sessions: [BreathSession]
    @State private var plan: SessionPlan?
    @State private var showReminders = false
    @State private var showFavorites = false

    var body: some View {
        @Bindable var profile = profile
        let stats = Stats(sessions: sessions)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    header(streak: stats.streak())
                    WeekStrip(stats: stats)
                    daily(minutes: $profile.dailyMinutes)
                    routines
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "For your goals")
                        ForEach(Catalog.recommended(for: profile.goals).prefix(4)) { exercise in
                            ExerciseRow(exercise: exercise) {
                                plan = .exercise(exercise, minutes: profile.dailyMinutes)
                            }
                        }
                    }
                    feelings
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(PageBackground())
            .navigationDestination(for: Category.self) { CategoryView(category: $0) }
            .sessionCover($plan)
            .sheet(isPresented: $showReminders) {
                NavigationStack { RemindersView(showsDone: true) }
            }
            .sheet(isPresented: $showFavorites) {
                NavigationStack { FavoritesView(showsDone: true) }
            }
        }
    }

    private func header(streak: Int) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            Label("\(streak)", systemImage: "flame.fill")
                .font(Theme.Typeface.headline.monospacedDigit())
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: 36)
                .background(Theme.surface, in: .capsule)
                .accessibilityLabel("\(streak) day streak")
            Spacer()
            Text(AppConfig.name)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            iconButton("bell", label: "Reminders") { showReminders = true }
            iconButton("heart", label: "Favorites") { showFavorites = true }
        }
        .padding(.top, Theme.Spacing.xs)
    }

    private func iconButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .background(Theme.surface, in: .circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    private func daily(minutes: Binding<Int>) -> some View {
        let exercise = profile.dailyExercise
        let quote = Quotes.today()
        return VStack(spacing: Theme.Spacing.lg) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text("“\(quote.text)”")
                    .font(.system(.title3, design: .serif).italic())
                    .foregroundStyle(Theme.ink)
                Text(quote.author)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            Button {
                plan = .exercise(exercise, minutes: minutes.wrappedValue)
            } label: {
                VStack(spacing: 2) {
                    Text("Start")
                        .font(Theme.Typeface.display)
                    Text(exercise.name)
                        .font(Theme.Typeface.label)
                        .opacity(0.9)
                }
                .foregroundStyle(.white)
                .frame(width: 156, height: 156)
                .background(Theme.breathGradient, in: .circle)
                .shadow(color: Color(rgb: 0xE0457B).opacity(0.35), radius: 24, y: 8)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Start daily breath, \(exercise.name), \(Formats.minutes(minutes.wrappedValue))")
            Menu {
                Picker("Minutes", selection: minutes) {
                    ForEach(Catalog.durations, id: \.self) { Text(Formats.minutes($0)).tag($0) }
                }
            } label: {
                HStack(spacing: Theme.Spacing.xxs) {
                    Text("\(Formats.minutes(minutes.wrappedValue)) · \(exercise.patternText)")
                    Image(systemName: "chevron.up.chevron.down").font(.caption2.weight(.bold))
                }
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tap)
                .background(Theme.hairline, in: .capsule)
            }
            .accessibilityLabel("Daily length, \(Formats.minutes(minutes.wrappedValue))")
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.lg)
        .sensoryFeedback(.selection, trigger: minutes.wrappedValue)
    }

    private var routines: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Routines")
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(Catalog.routines) { routine in
                        ArtTile(title: routine.name, subtitle: Formats.minutes(routine.minutes),
                                category: routine.category, favoriteID: routine.id, height: 210) {
                            plan = .routine(routine)
                        }
                        .frame(width: 160)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
        }
    }

    private var feelings: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "By feeling")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: Theme.Spacing.sm)], spacing: Theme.Spacing.sm) {
                ForEach(Category.allCases) { category in
                    NavigationLink(value: category) {
                        VStack(spacing: Theme.Spacing.xs) {
                            Image(systemName: category.symbol)
                                .font(.title3)
                                .foregroundStyle(Theme.accent)
                            Text(category.title)
                                .font(Theme.Typeface.label)
                                .foregroundStyle(Theme.ink)
                        }
                        .frame(maxWidth: .infinity, minHeight: 72)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
    }
}
