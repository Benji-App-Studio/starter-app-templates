import SwiftData
import SwiftUI

/// Group, kept on the phone: each habit you add races its own past. Rows for this week, last week and
/// the best week, each with a character, a bar and the days met. Pro.
struct GroupView: View {
    @Environment(AppModel.self) private var model
    @Query(filter: #Predicate<Habit> { !$0.isArchived && $0.inGroup }, sort: \Habit.sortOrder) private var racing: [Habit]
    @State private var choosing = false
    @State private var barsFilled = 0.0

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "Group") {
                EmptyView()
            } trailing: {
                CircleIconButton(symbol: "plus", label: "Add habits to the race", filled: true, size: Theme.Size.cardButton - Theme.Spacing.xxs) {
                    if model.requirePro() { choosing = true }
                }
            }
            if racing.isEmpty {
                empty
            } else {
                ScrollView {
                    LazyVStack(spacing: Theme.Spacing.md) {
                        ForEach(racing) { RaceCard(habit: $0, filled: barsFilled) }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.xs)
                    .padding(.bottom, Theme.Size.moodButton + Theme.Spacing.xxl)
                }
                .scrollIndicators(.hidden)
            }
        }
        .background(Theme.background)
        .fillIn(.group, progress: $barsFilled)
        .sheet(isPresented: $choosing) { GroupPicker() }
    }

    private var empty: some View {
        VStack(spacing: Theme.Spacing.md) {
            Spacer()
            Image("art-group")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.illustrationSmall, height: Theme.Size.illustrationSmall)
                .padding(Theme.Spacing.lg)
                .background(Theme.wash, in: .circle)
                .accessibilityHidden(true)
            Text("Race your past self")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            Text("It is always nice to have someone by your side, and the best rival is last week's you. Tap + to add a habit.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.xl)
    }
}
