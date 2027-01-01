import StoreKit
import SwiftData
import SwiftUI

/// The day as a glass: the number, the marks on its side, the friend on the water, and the cups.
struct TodayView: View {
    let book: DayBook
    let layout: TodayLayout
    let desk: PourDesk
    @Environment(AppModel.self) private var model
    @Environment(WaterBody.self) private var water
    @Environment(DayClock.self) private var clock
    @Environment(HydrationSettings.self) private var settings
    @Environment(Rewards.self) private var rewards
    @Environment(Navigator.self) private var navigator
    @Environment(DrinkLog.self) private var log
    @Environment(\.modelContext) private var context
    @Environment(\.requestReview) private var requestReview
    @Query(filter: #Predicate<Beverage> { $0.enabled }, sort: \Beverage.order) private var beverages: [Beverage]

    @State private var hasCome = false
    @State private var words: CGFloat = 150
    @State private var shelf: CGFloat = 190

    /// The cups go down when another page is asked for, before the water has closed over this one.
    private var isHere: Bool { hasCome && navigator.tab == .today }
    private var intake: DayIntake { book.day(clock.today, today: clock.today) }
    private var place: TodayLayout {
        var result = layout
        result.words = words
        result.shelf = shelf
        return result
    }
    private var pace: Double { Pace(wake: settings.reminderStart, sleep: settings.reminderEnd).share(at: clock.now) }
    /// Cups that need Pro are not on the shelf of someone without it.
    private var cups: [Beverage] { beverages.filter { model.entitled || $0.free || $0.isCustom } }

    var body: some View {
        ZStack {
            Submerged(water: water) {
                ZStack(alignment: .topLeading) {
                    JugScale(layout: place, goalMl: intake.goalMl, unit: settings.unit, pace: intake.isComplete ? nil : pace,
                             hour: clock.now.formatted(.dateTime.hour()))
                    TodayWords(title: clock.now.formatted(.dateTime.weekday(.wide).day().month(.wide)), ml: intake.hydrationMl,
                               under: "of \(Volume.amount(intake.goalMl, in: settings.unit))", unit: settings.unit, note: note)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(Volume.spoken(intake.hydrationMl, of: intake.goalMl, in: settings.unit)). \(note)")
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { words = $0 }
                        .containerRelativeFrame(.horizontal, alignment: .leading) { width, _ in width * 0.6 - Theme.Spacing.gutter }
                        .padding(.leading, Theme.Spacing.gutter)
                        .padding(.top, layout.safeTop + 4)
                }
                .ignoresSafeArea()
            }
            .allowsHitTesting(false)
            .opacity(isHere ? 1 : 0)

            floaters

            VStack(spacing: Theme.Spacing.sm) {
                Spacer()
                message
                CupShelf(beverages: cups, unit: settings.unit,
                         onPour: { pour($0, $0.sizeMl) },
                         onAmount: { navigator.sheet = .pour($0, day: clock.today) },
                         onMore: { navigator.sheet = .drinks(day: clock.today) })
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                        shelf = $0 + Theme.Size.tabBar + Theme.Spacing.sm + layout.barLift
                    }
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.bottom, Theme.Size.tabBar + Theme.Spacing.sm + layout.barLift)
            .offset(y: isHere ? 0 : shelf + 120)
        }
        .animation(Motion.arrive, value: isHere)
        .animation(Motion.quick, value: messageKind)
        .onAppear {
            hasCome = true
            if water.friend == nil { water.show(rewards.activeCritter) }
            water.friendPlace = WaterBody.friendHome
            water.hasBottle = letter != nil
        }
        .onChange(of: letter?.id) { water.hasBottle = letter != nil }
        .onChange(of: place, initial: true) { _, new in
            water.friendHeight = new.friendHeight
            water.stand(at: new.top(for: intake.share))
        }
        .onChange(of: intake.goalMl) { water.stand(at: place.top(for: intake.share)) }
        .onChange(of: intake.hydrationMl) { old, new in
            water.stand(at: place.top(for: intake.share))
            if old < intake.goalMl, new >= intake.goalMl { filled() }
        }
        .haptic(.impact(weight: .light), trigger: desk.landings, enabled: settings.haptics)
        .haptic(.success, trigger: intake.isComplete, enabled: settings.haptics) { old, new in !old && new }
    }

    // MARK: What floats

    /// The first letter of today, until it is read. The others wait in Me.
    private var letter: Tip? {
        guard let tip = TipCatalog.today(clock.today).first, !rewards.isRead(tip) else { return nil }
        return tip
    }

    /// The water is one picture. These are the places in it that can be touched.
    private var floaters: some View {
        GeometryReader { box in
            let top = place.top(for: intake.share) - layout.safeTop
            Button { water.dunk() } label: { Color.clear.contentShape(.rect) }
                .frame(width: place.friendHeight * 0.66, height: place.friendHeight)
                .position(x: box.size.width * WaterBody.friendHome, y: top - place.friendHeight * 0.16)
                .accessibilityLabel("\(rewards.activeCritter.name) floats on the water")
            if let letter {
                Button { navigator.sheet = .letter(letter) } label: { Color.clear.contentShape(.rect) }
                    .frame(width: 104, height: 64)
                    .position(x: box.size.width * WaterBody.bottlePlace, y: top - 6)
                    .accessibilityLabel("A letter in a bottle")
            }
        }
    }

    // MARK: Messages

    private enum MessageKind: Hashable { case none, poured(PersistentIdentifier), full }

    private var messageKind: MessageKind {
        if let drink = desk.last { return .poured(drink.persistentModelID) }
        return intake.isComplete && rewards.celebratedDay != clock.today ? .full : .none
    }

    private var canMeet: Bool {
        !rewards.needsPro(isPro: model.entitled) && rewards.canCollect(today: clock.today, goalMet: intake.isComplete)
    }

    @ViewBuilder private var message: some View {
        switch messageKind {
        case .none: EmptyView()
        case .poured:
            if let drink = desk.last {
                ShelfMessage(text: "\(drink.name), \(Volume.amount(drink.amountMl, in: settings.unit))", actions: [
                    .init("Change") { navigator.sheet = .change(drink) },
                    .init("Undo") { desk.undo(water: water, log: log, context: context) },
                ])
                .id(drink.persistentModelID)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        case .full:
            ShelfMessage(text: canMeet ? "A new friend is here" : "Your glass is full", actions: [
                .init("Share") { navigator.sheet = .share },
                canMeet ? .init("Let in") { meet() } : .init("Close") { rewards.celebratedDay = clock.today },
            ])
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }

    private var note: String {
        if intake.isComplete { return "Your glass is full. Drink when you like." }
        if intake.drinks.isEmpty { return "An empty glass. Tap a cup to pour." }
        let behind = Int(Double(intake.goalMl) * pace) - intake.hydrationMl
        let glasses = (behind + 200) / Volume.glassMl
        if behind > 120, glasses <= 3 {
            return glasses <= 1 ? "One more glass and you are on time." : "\(glasses) more glasses and you are on time."
        }
        return "\(Volume.amount(intake.remainingMl, in: settings.unit)) to go"
    }

    // MARK: What happens

    private func pour(_ beverage: Beverage, _ ml: Int) {
        desk.pour(beverage, ml: ml, goalMl: book.goalMl, water: water, log: log, context: context)
    }

    private func filled() {
        water.swell()
        // Asked once, after three full days, when the moment is a good one.
        guard !rewards.askedForRating, book.streak(today: clock.today) >= 3 else { return }
        rewards.askedForRating = true
        Task {
            try? await Task.sleep(for: .seconds(5))
            requestReview()
        }
    }

    private func meet() {
        rewards.celebratedDay = clock.today
        if let critter = rewards.collectNext(today: clock.today) { water.change(to: critter) }
    }
}
