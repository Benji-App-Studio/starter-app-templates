import SwiftUI

/// Three cards worked out from the reader's own numbers: today's goal, the next level, and the
/// books finished this year.
struct SuggestionCarousel: View {
    let stats: ReadingStats
    let books: [Book]
    @Environment(AppModel.self) private var model

    private struct Suggestion: Identifiable {
        var id: String { title }
        let symbol: String
        let title: String
        let text: String
    }

    private var suggestions: [Suggestion] {
        let today = DayKey.today
        let done = model.dailyUnit == .minutes ? stats.seconds(on: today) / 60 : stats.pages(on: today)
        let left = max(model.dailyGoal - done, 0)
        let year = Calendar.current.component(.year, from: .now)
        let finishedThisYear = books.filter {
            $0.status == .finished && $0.finishedAt.map { Calendar.current.component(.year, from: $0) == year } == true
        }.count
        let goal: Suggestion = left == 0
            ? Suggestion(symbol: "trophy.fill", title: "You are on track!",
                         text: "Today's goal is done. Keep up the good work!")
            : Suggestion(symbol: "target", title: "\(left) \(model.dailyUnit.noun) to go",
                         text: "Read a little more today to reach your daily goal.")
        return [
            goal,
            Suggestion(symbol: "star.fill", title: "Level up",
                       text: "Only \(stats.minutesToNextLevel) minutes left to get to the next level."),
            Suggestion(symbol: "calendar", title: String(year),
                       text: "This year you finished \(finishedThisYear) book\(finishedThisYear == 1 ? "" : "s") so far. Your goal is \(model.yearlyBooks)."),
        ]
    }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                ForEach(suggestions) { suggestion in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Image(systemName: suggestion.symbol)
                            .font(.title2)
                            .foregroundStyle(Theme.onAccent)
                        Text(suggestion.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.onAccent)
                        Text(suggestion.text)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.onAccent.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(width: Theme.Size.ring, alignment: .leading)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.card))
                    .accessibilityElement(children: .combine)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }
}
