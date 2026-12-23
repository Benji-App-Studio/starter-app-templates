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
    @State private var showSounds = false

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
            .sheet(isPresented: $showSounds) {
                SessionSoundSheet()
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
            Spacer(minLength: Theme.Spacing.xs)
            Wordmark(color: Theme.ink)
            Spacer(minLength: Theme.Spacing.xs)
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

    /// The daily breath on a fixed dusk panel: the quote of the day, the white Start circle between
    /// the haptics switch and the sound sheet, and the length under it.
    private func daily(minutes: Binding<Int>) -> some View {
        let exercise = profile.dailyExercise
        let quote = Quotes.today()
        return VStack(spacing: Theme.Spacing.xl) {
            VStack(spacing: Theme.Spacing.xs) {
                Text("“\(quote.text)”")
                    .font(Theme.Typeface.emphasisSmall)
                    .foregroundStyle(Theme.Dusk.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(quote.author)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.Dusk.secondary)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            HStack(spacing: 0) {
                RoundControl(symbol: profile.vibration ? "iphone.radiowaves.left.and.right" : "iphone.slash",
                             label: profile.vibration ? "Breath haptics on" : "Breath haptics off") {
                    profile.vibration.toggle()
                }
                .frame(maxWidth: .infinity)
                Button {
                    plan = .exercise(exercise, minutes: minutes.wrappedValue)
                } label: {
                    VStack(spacing: 2) {
                        Text("Start")
                            .font(Theme.Typeface.title)
                        Text(exercise.name)
                            .font(Theme.Typeface.label)
                            .opacity(0.6)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .padding(.horizontal, Theme.Spacing.sm)
                    .foregroundStyle(Theme.Dusk.onLight)
                    .frame(width: Theme.Size.start, height: Theme.Size.start)
                    .background(.white, in: .circle)
                    .shadow(color: .white.opacity(0.35), radius: 28)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Start daily breath, \(exercise.name), \(Formats.minutes(minutes.wrappedValue))")
                RoundControl(symbol: "slider.horizontal.3", label: "Sound and feel") { showSounds = true }
                    .frame(maxWidth: .infinity)
            }
            Menu {
                Picker("Minutes", selection: minutes) {
                    ForEach(Catalog.durations, id: \.self) { Text(Formats.minutes($0)).tag($0) }
                }
            } label: {
                HStack(spacing: Theme.Spacing.xs) {
                    Text(Formats.minutes(minutes.wrappedValue))
                    Image(systemName: "chevron.up.chevron.down").font(.caption2.weight(.bold))
                }
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.Dusk.ink)
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(minHeight: Theme.Size.tap)
                .background(Theme.Dusk.glass, in: .capsule)
                .overlay { Capsule().strokeBorder(Theme.Dusk.cardStroke, lineWidth: 1) }
            }
            .accessibilityLabel("Daily length, \(Formats.minutes(minutes.wrappedValue))")
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.xl)
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                Theme.Dusk.gradient
                RadialGradient(colors: [Theme.Dusk.coral.opacity(0.4), .clear],
                               center: .init(x: 0.5, y: 1.1), startRadius: 10, endRadius: 320)
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.panel))
        }
        .environment(\.colorScheme, .dark)
        .sensoryFeedback(.selection, trigger: minutes.wrappedValue)
        .sensoryFeedback(.selection, trigger: profile.vibration)
    }

    private var routines: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Routines")
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(Catalog.routines) { routine in
                        ArtTile(title: routine.name, subtitle: Formats.minutes(routine.minutes),
                                category: routine.category, favoriteID: routine.id, height: 220, showsPlay: true) {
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
                            IconImage(name: category.icon, size: 40)
                            Text(category.title)
                                .font(Theme.Typeface.label)
                                .foregroundStyle(Theme.ink)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .padding(.vertical, Theme.Spacing.sm)
                        .frame(maxWidth: .infinity, minHeight: 92)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .strokeBorder(Theme.hairline, lineWidth: 1)
                        }
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
    }
}
