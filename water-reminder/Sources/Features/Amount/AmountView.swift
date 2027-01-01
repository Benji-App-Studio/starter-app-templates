import SwiftData
import SwiftUI

/// How much of one drink: pull the level in the cup, use the buttons, or type it.
struct AmountView: View {
    enum Job {
        case pour(Beverage, day: String)
        case change(Drink)
    }

    let job: Job
    /// Gives back the amount for a drink that is poured on Today, so the water can show it.
    let onPour: (Beverage, Int, String, Date) -> Void
    @Environment(HydrationSettings.self) private var settings
    @Environment(DrinkLog.self) private var log
    @Environment(DayClock.self) private var clock
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var ml: Int
    @State private var time: Date
    @State private var typed = ""
    @FocusState private var isTyping: Bool

    private let name: String, cup: CupStyle, color: UInt32, hydration: Int, capacity: Int, day: String

    init(job: Job, onPour: @escaping (Beverage, Int, String, Date) -> Void) {
        self.job = job
        self.onPour = onPour
        switch job {
        case .pour(let beverage, let day):
            (name, cup, color, hydration) = (beverage.name, beverage.cup, beverage.hex, beverage.hydration)
            capacity = beverage.cup.capacityMl(forSize: beverage.sizeMl)
            self.day = day
            _ml = State(initialValue: beverage.sizeMl)
            _time = State(initialValue: DayKey.time(.now, on: day))
        case .change(let drink):
            (name, cup, color, hydration) = (drink.name, drink.cup, drink.hex, drink.hydration)
            capacity = max(drink.cup.capacityMl(forSize: drink.amountMl), drink.amountMl)
            day = drink.day
            _ml = State(initialValue: drink.amountMl)
            _time = State(initialValue: drink.loggedAt)
        }
    }

    private var unit: VolumeUnit { settings.unit }
    private var step: Int { unit == .ml ? 50 : Volume.fromOz(1) }
    /// The time matters for a drink of another day or one that is changed.
    private var asksTime: Bool {
        if case .pour = job { return day != clock.today }
        return true
    }

    var body: some View {
        SheetPage(title: name, note: hydration == 100 ? nil : "\(hydration)% of it counts as water.") {
            VStack(spacing: Theme.Spacing.md) {
                if !isTyping { level }
                amount
                if asksTime, !isTyping {
                    Card(padding: Theme.Spacing.md) {
                        DatePicker("Time", selection: $time, in: range, displayedComponents: .hourAndMinute)
                            .font(Theme.Typeface.strong)
                            .foregroundStyle(Theme.ink)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        } foot: {
            VStack(spacing: Theme.Spacing.xxs) {
                MainButton(title: saveTitle, ground: .card, action: save)
                if case .change(let drink) = job, !isTyping {
                    QuietButton(title: "Delete this drink", color: Theme.danger) {
                        dismiss()
                        log.remove(drink, context: context)
                    }
                }
            }
        }
        .presentationDetents([.large])
        .onChange(of: isTyping) { _, now in
            if now { typed = Volume.value(ml, in: unit).formatted(.number.grouping(.never)) } else { takeTyped() }
        }
    }

    private var saveTitle: String {
        if case .pour = job { return "Pour \(Volume.amount(ml, in: unit))" }
        return "Save"
    }

    private var level: some View {
        GeometryReader { box in
            CupLevel(style: cup, color: color, level: Double(ml) / Double(capacity))
                .overlay(alignment: .top) {
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0B2A38))
                        .frame(width: 44, height: 44)
                        .background(.white, in: .circle)
                        .overlay(Circle().strokeBorder(Color(hex: 0x0B2A38).opacity(0.12)))
                        .offset(y: box.size.height * (1 - min(1, Double(ml) / Double(capacity))) - 22)
                }
                .contentShape(.rect)
                .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                    let share = 1 - value.location.y / box.size.height
                    set(Int((Double(capacity) * share / Double(step)).rounded()) * step, upTo: capacity)
                })
        }
        .frame(width: 216, height: 270)
        .padding(.top, Theme.Spacing.sm)
        .accessibilityElement()
        .accessibilityLabel("Amount")
        .accessibilityValue(Volume.amount(ml, in: unit))
        .accessibilityAdjustableAction { direction in set(ml + (direction == .increment ? step : -step), upTo: 2000) }
    }

    private var amount: some View {
        HStack(spacing: Theme.Spacing.md) {
            round("minus", "Less") { set(ml - step, upTo: 2000) }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                TextField("0", text: $typed)
                    .keyboardType(.numberPad)
                    .focused($isTyping)
                    .font(Theme.Typeface.display)
                    .multilineTextAlignment(.trailing)
                    .fixedSize()
                    .opacity(isTyping ? 1 : 0)
                    .overlay(alignment: .trailing) {
                        if !isTyping {
                            Text(Volume.value(ml, in: unit).formatted())
                                .font(Theme.Typeface.display).fixedSize()
                                .contentTransition(.numericText(value: Double(ml)))
                                .allowsHitTesting(false)
                        }
                    }
                    .accessibilityLabel("Amount in \(unit.title)")
                Text(unit.symbol).font(Theme.Typeface.number)
            }
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
            .onTapGesture { isTyping = true }
            round("plus", "More") { set(ml + step, upTo: 2000) }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .haptic(.selection, trigger: ml, enabled: settings.haptics)
        .onAppear { typed = Volume.value(ml, in: unit).formatted(.number.grouping(.never)) }
    }

    private func round(_ symbol: String, _ name: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.accent)
                .frame(width: 56, height: 56)
                .background(Theme.card, in: .circle)
        }
        .buttonStyle(SinkStyle())
        .accessibilityLabel(name)
    }

    private var range: ClosedRange<Date> {
        let start = DayKey.date(for: day)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start)?.addingTimeInterval(-1) ?? start
        return start...(day == clock.today ? max(start, min(end, .now)) : end)
    }

    private func set(_ value: Int, upTo limit: Int) {
        let new = min(limit, max(step, value))
        withAnimation(Motion.quick) { ml = new }
        typed = Volume.value(new, in: unit).formatted(.number.grouping(.never))
    }

    private func takeTyped() {
        guard let number = Int(typed.filter(\.isNumber)), number > 0 else {
            typed = Volume.value(ml, in: unit).formatted(.number.grouping(.never))
            return
        }
        ml = min(2000, max(5, Volume.ml(from: Double(number), in: unit)))
        typed = Volume.value(ml, in: unit).formatted(.number.grouping(.never))
    }

    private func save() {
        if isTyping { takeTyped(); isTyping = false }
        dismiss()
        switch job {
        case .pour(let beverage, let day): onPour(beverage, ml, day, asksTime ? time : .now)
        case .change(let drink): log.update(drink, amountMl: ml, loggedAt: time, context: context)
        }
    }
}
