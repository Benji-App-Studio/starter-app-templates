import SwiftData
import SwiftUI

/// Builds the sheet that is open.
struct SheetHost: View {
    let sheet: AppSheet
    let book: DayBook
    let desk: PourDesk
    @Environment(Navigator.self) private var navigator
    @Environment(WaterBody.self) private var water
    @Environment(DayClock.self) private var clock
    @Environment(DrinkLog.self) private var log
    @Environment(\.modelContext) private var context

    var body: some View {
        switch sheet {
        case .pour(let beverage, let day): AmountView(job: .pour(beverage, day: day), onPour: pour)
        case .change(let drink): AmountView(job: .change(drink), onPour: pour).onAppear { desk.forget() }
        case .drinks(let day):
            DrinksView(day: day, onPick: { navigator.sheet = .pour($0, day: day) }, onEdit: { navigator.sheet = .myDrinks },
                       onLocked: { navigator.askPrice(.drinks, water: water) })
        case .myDrinks: MyDrinksView { navigator.askPrice($0, water: water) }
        case .goal: GoalView()
        case .reminders: RemindersView()
        case .letter(let tip): LetterView(tip: tip)
        case .letters: LettersView(onOpen: { navigator.sheet = .letter($0) }, onLocked: { navigator.askPrice(.letters, water: water) })
        case .challenge(let challenge):
            ChallengeView(challenge: challenge, book: book, onLocked: { navigator.askPrice(.challenges, water: water) }) { critter in
                navigator.go(.today, water: water) { water.welcome(critter) }
            }
        case .share: ShareView(intake: book.day(clock.today, today: clock.today))
        }
    }

    private func pour(_ beverage: Beverage, _ ml: Int, _ day: String, _ date: Date) {
        if day == clock.today, navigator.page == .today {
            // The sheet goes down first, or the stream falls behind it.
            desk.pour(beverage, ml: ml, goalMl: book.goalMl, water: water, log: log, context: context, after: .milliseconds(380))
        } else {
            log.pour(ml, of: beverage, on: day, at: date, goalMl: book.day(day, today: clock.today).goalMl, context: context)
        }
    }
}
