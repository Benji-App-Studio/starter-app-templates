import SwiftUI

/// The sentence over the flower: today, or the day whose petal is held up.
struct FlowerWords: View {
    let diary: Diary
    @Environment(AppModel.self) private var model
    @Environment(FlowerStage.self) private var stage
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var words: CycleWords {
        if let chosen = stage.chosen, let day = FlowerDay(chosen, in: diary) { return day.words(diary) }
        return .today(diary, goal: model.goal, isChild: model.isChild(diary.today))
    }

    var body: some View {
        let words = words, isDay = stage.chosen != nil
        ZStack(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 4) {
                if !isDay { Text(diary.today.spoken).font(Theme.Typeface.note.weight(.medium)).foregroundStyle(Theme.ink.opacity(0.78)) }
                Text(words.title).font(Theme.Typeface.number).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                Text(words.text).font(Theme.Typeface.body).foregroundStyle(Theme.ink.opacity(0.86))
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            // From day to day the words just change; between today and a day they slide.
            .id(isDay ? "day" : words.title)
            .transition(change)
        }
        .animation(Motion.arrive, value: isDay ? "day" : words.title)
        .allowsHitTesting(false)
        .accessibilityElement(children: .combine)
    }

    private var change: AnyTransition {
        reduceMotion ? .opacity : .asymmetric(insertion: .offset(y: 22).combined(with: .opacity).animation(Motion.arrive.delay(0.12)),
                                              removal: .offset(y: -22).combined(with: .opacity).animation(.easeIn(duration: 0.16)))
    }
}

/// What one petal stands for: a day, or a week while pregnant.
struct FlowerDay: Equatable {
    let day: Day
    let week: Int?

    init?(_ index: Int, in diary: Diary) {
        guard let start = diary.book.current?.start else { return nil }
        week = diary.book.input.isPregnant ? index + 1 : nil
        day = start + (week == nil ? index : index * 7)
    }

    func words(_ diary: Diary) -> CycleWords {
        guard let week else { return .day(day, diary) }
        return CycleWords(title: "Week \(week)", text: "\(Day.span(day...(day + 6))).")
    }
}
