import Observation
import SwiftUI

/// The one candle of the app, and the light it gives. Pages tell it what happens (`show`, `light`, `blowOut`, `dip`,
/// `cut`); `TableScene` draws it. Its height is real time: one hour of wax for each hour of the fast.
@Observable
final class Candle {
    /// A big moment. The words and buttons of the page leave while it runs.
    enum Moment: Equatable {
        case none
        case lighting
        /// Pip takes a breath.
        case blowing
        /// It is out: the smoke writes how long it burned.
        case smoke(TimeInterval)
        /// It was lit again after it had been blown out.
        case relighting
    }

    private(set) var moment = Moment.none
    /// The flame gives the light of the room. The look of the whole app follows it (see `RootView`).
    private(set) var isBurning = false
    private(set) var pose = PipPose.watch
    /// False with Reduce Motion: things change in place, and the flame stands still.
    var isMoving = true { didSet { touch() } }
    /// Nobody sees the table, so nothing is drawn.
    var isHidden = false { didSet { touch() } }
    /// Grows with every change, so a scene that stands still draws again.
    private(set) var changes = 0

    /// When it was lit. Nil for a new candle.
    @ObservationIgnored private(set) var startedAt: Date?
    /// The hours beside a new candle count from here. Nil counts from now.
    @ObservationIgnored var plannedStart: Date? { didSet { touch() } }
    /// Its full length in hours.
    @ObservationIgnored private(set) var hours = Glide(16)
    /// Hours that are still to be added to or taken from what the clock says, after a change of the start.
    @ObservationIgnored private(set) var shift = Glide(0)
    @ObservationIgnored private(set) var flame = Glide(0)
    /// How far the flame is blown to the left, 0 to 1.
    @ObservationIgnored private(set) var gust = Glide(0)
    /// 1 when the candle is the only light, 0 in the morning.
    @ObservationIgnored private(set) var candlelight = Glide(0)
    /// 1 for the evening light of the lamp, for the dark look.
    @ObservationIgnored private(set) var dusk = Glide(0)
    @ObservationIgnored private(set) var plate = Glide(0)
    @ObservationIgnored private(set) var lid = Glide(0)
    /// Where the candle stands beside its place: -1 is out of sight.
    @ObservationIgnored private(set) var aside = Glide(0)
    @ObservationIgnored private(set) var match = Glide(0)
    /// How thick the wax is, from a bare wick to a finished candle.
    @ObservationIgnored private(set) var thickness = Glide(1)
    /// How many hours are pressed into the wax, from the top.
    @ObservationIgnored private(set) var pressed = Glide(24)
    @ObservationIgnored private(set) var pot = Glide(0)
    @ObservationIgnored private(set) var panel = Glide(0)
    @ObservationIgnored private(set) var dipAt: Date?
    @ObservationIgnored private(set) var smokeAt: Date?
    /// How many hours of wax were under the smoke when it began.
    @ObservationIgnored private(set) var smokeFrom = 0.0
    /// The piece that was cut off: when, and how many hours long.
    @ObservationIgnored private(set) var cutPiece: (date: Date, hours: Double)?
    /// The finger on the table, in the scene.
    @ObservationIgnored var finger: CGPoint? { didSet { if !isMoving { touch() } } }
    @ObservationIgnored private var isDark = false
    @ObservationIgnored private var running: Task<Void, Never>?

    var isBusy: Bool { moment != .none }

    // MARK: What the data says

    /// Puts the table as the data says. Nothing burns without `startedAt`.
    func show(hours: Int, startedAt: Date?, now: Date = .now) {
        guard !isBusy else { return }
        if let startedAt, let old = self.startedAt, isBurning {
            // The start was changed, or the candle was cut: the wax moves there.
            let before = left(at: now)
            self.startedAt = startedAt
            self.hours.go(to: Double(hours), in: pace(0.9), curve: .settle)
            shift.jump(to: 0)
            if old != startedAt { shift.go(to: 0, in: 0); shift = Self.glide(from: before - left(at: now), in: pace(1.1)) }
        } else {
            let isNew = (startedAt != nil) != isBurning
            plannedStart = nil
            self.startedAt = startedAt
            if isNew || startedAt != nil { self.hours.jump(to: Double(hours)) } else { self.hours.go(to: Double(hours), in: pace(0.7), curve: .settle) }
            shift.jump(to: 0)
            isBurning = startedAt != nil
            flame.jump(to: isBurning ? 1 : 0)
            gust.jump(to: 0)
            plate.jump(to: isBurning ? 0 : 1)
            lid.jump(to: 0)
            aside.jump(to: 0)
            pressed.jump(to: 24)
            thickness.jump(to: 1)
            smokeAt = nil
            pose = isBurning ? restingPose(now) : .dine
            applyLight(in: 0)
        }
        touch()
    }

    /// The look of the phone or of the app changed.
    func setDark(_ dark: Bool) {
        guard dark != isDark else { return }
        isDark = dark
        // In the middle of a big moment the light goes on to where the new look needs it.
        applyLight(in: pace(isBusy ? 1.9 : 0.6))
        touch()
    }

    /// The person chose another look in Me.
    func refreshLight() {
        guard !isBusy else { return }
        applyLight(in: pace(0.6))
        touch()
    }

    /// Pip goes to sleep late in the evening and wakes up in the morning.
    func lookAtClock(_ now: Date = .now) {
        guard !isBusy, isBurning else { return }
        let new = restingPose(now)
        if new != pose, pose == .watch || pose == .asleep { pose = new }
    }

    /// Hours of wax that are left.
    func left(at date: Date) -> Double {
        let full = hours.value(at: date)
        guard let startedAt else { return full }
        let burned = max(0, date.timeIntervalSince(startedAt)) / 3600
        return min(full, max(0, full - burned + shift.value(at: date)))
    }

    // MARK: Big moments

    /// The match comes closer while the button is held.
    func bringMatch(_ near: Bool) {
        match.go(to: near ? 1 : 0, in: pace(near ? 1.0 : 0.35), curve: near ? .smooth : .out)
        touch()
    }

    /// The wick catches the flame, and the dark comes in from the edges.
    func light(startedAt start: Date) {
        begin(.lighting) {
            self.startedAt = start
            // A candle that should have been lit earlier burns down to its place.
            self.shift = Self.glide(from: Date.now.timeIntervalSince(start) / 3600, in: self.pace(1.6), after: 0.7)
            self.flame.go(to: 1, in: self.pace(0.9), curve: .settle)
            self.match.go(to: 0, in: self.pace(0.5), after: 0.25)
            self.plate.go(to: 0, in: self.pace(0.5), curve: .fall)
            self.applyLight(in: self.pace(1.9), burning: true)
            await self.rest(0.55)
            self.isBurning = true
            self.pose = self.restingPose(.now)
            self.touch()
            await self.rest(1.25)
        }
    }

    /// Pip blows, or a finger pushed the flame: it lies flat and goes out, the smoke writes the time, and the day comes.
    func blowOut(after burned: TimeInterval, byPip: Bool, nextHours: Int) {
        begin(.blowing) {
            if byPip, self.isMoving {
                let wasAsleep = self.pose != .watch
                self.pose = .watch
                if wasAsleep { await self.rest(0.75) }
                self.pose = .blow
                self.touch()
                await self.rest(1.9)
            }
            self.gust.go(to: 1, in: self.pace(0.22), curve: .out)
            self.flame.go(to: 0, in: self.pace(0.3), after: self.pace(0.12), curve: .fall)
            self.smokeFrom = self.left(at: .now)
            self.smokeAt = Date.now.addingTimeInterval(self.pace(0.3))
            self.moment = .smoke(burned)
            self.candlelight.go(to: 0.8, in: self.pace(0.5), after: self.pace(0.2))
            self.touch()
            await self.rest(3.3)
            self.isBurning = false
            self.applyLight(in: self.pace(2.0), burning: false)
            self.aside.go(to: -1, in: self.pace(0.6), curve: .fall)
            self.touch()
            await self.rest(0.65)
            self.standNew(hours: nextHours)
            self.pose = .dine
            self.plate.go(to: 1, in: self.pace(0.5), curve: .out)
            self.lid.jump(to: 1)
            self.lid.go(to: 0, in: self.pace(0.9), after: self.pace(0.75))
            self.touch()
            await self.rest(1.3)
        }
    }

    /// It was blown out by mistake: the same candle comes back and burns on.
    func relight(hours: Int, startedAt start: Date) {
        begin(.relighting) {
            self.aside.go(to: -1, in: self.pace(0.4), curve: .fall)
            self.touch()
            await self.rest(0.42)
            self.hours.jump(to: Double(hours))
            self.shift.jump(to: 0)
            self.startedAt = start
            self.aside.go(to: 0, in: self.pace(0.5), curve: .out)
            self.plate.go(to: 0, in: self.pace(0.4), curve: .fall)
            self.flame.go(to: 1, in: self.pace(0.7), after: self.pace(0.45), curve: .settle)
            self.applyLight(in: self.pace(1.4), burning: true)
            self.touch()
            await self.rest(0.6)
            self.isBurning = true
            self.pose = self.restingPose(.now)
            self.touch()
            await self.rest(0.9)
        }
    }

    // MARK: Making a candle

    /// The first start: a bare wick over a pot of wax. `depth` is how often it was dipped, 0 to 1.
    func startDipping(at depth: Double) {
        running?.cancel()
        moment = .none
        startedAt = nil
        isBurning = false
        flame.jump(to: 0)
        plate.jump(to: 0)
        shift.jump(to: 0)
        smokeAt = nil
        panel.go(to: 1, in: pace(0.7))
        pose = .watch
        applyLight(in: 0)
        // The candle of the page before goes; then the wick comes with the pot.
        aside.go(to: -1, in: pace(0.35), curve: .fall)
        touch()
        running = Task {
            if isMoving { await rest(0.36) }
            guard !Task.isCancelled else { return }
            hours.jump(to: 21)
            pressed.jump(to: 0)
            thickness.jump(to: depth)
            aside.go(to: 0, in: pace(0.55), curve: .out)
            pot.go(to: 1, in: pace(0.6), curve: .out)
            touch()
        }
    }

    /// The table as it is when no candle burns: the plate comes, and Pip has his napkin on.
    func setTable(hours length: Int) {
        guard !isBusy, !isBurning else { return }
        pot.jump(to: 0)
        pressed.jump(to: 24)
        thickness.jump(to: 1)
        if abs(hours.to - Double(length)) > 0.01 { hours.go(to: Double(length), in: pace(0.5), curve: .settle) }
        plate.go(to: 1, in: pace(0.6), curve: .out)
        pose = .dine
        touch()
    }

    /// Down into the wax, and up again a little thicker.
    func dip(to depth: Double) {
        guard isMoving else { thickness.jump(to: depth); return touch() }
        dipAt = .now
        thickness.go(to: depth, in: 0.3, after: 0.45)
        touch()
    }

    /// Back to a thinner candle, without a dip.
    func undip(to depth: Double) {
        thickness.go(to: depth, in: pace(0.4))
        touch()
    }

    /// The pot goes, the candle stands on the table, and is cut to the right length. Then the hours are pressed into it.
    func finishDipping(hours length: Int) {
        pot.go(to: 0, in: pace(0.5), curve: .fall)
        panel.go(to: 0, in: pace(0.9), after: pace(0.15))
        thickness.go(to: 1, in: pace(0.4))
        running?.cancel()
        running = Task {
            await rest(1.1)
            guard !Task.isCancelled else { return }
            cut(to: length)
            await rest(0.45)
            guard !Task.isCancelled else { return }
            pressed.go(to: Double(length), in: pace(1.5))
            touch()
        }
        touch()
    }

    /// A new length. A longer candle grows; from a shorter one a piece falls off.
    func cut(to length: Int) {
        let old = hours.value(at: .now)
        let new = Double(length)
        guard abs(old - new) > 0.01 else { return }
        if new < old, startedAt == nil, isMoving {
            cutPiece = (.now, old - new)
            hours.jump(to: new)
        } else {
            hours.go(to: new, in: pace(0.5), curve: .settle)
        }
        touch()
    }

    /// The length follows a finger.
    func stretch(to length: Double) {
        cutPiece = nil
        hours.jump(to: length)
        touch()
    }

    /// A page lies on the table, or is taken away.
    func cover(_ covered: Bool, animated: Bool = true) {
        let target = covered ? 1.0 : 0
        guard panel.to != target else { return }
        panel.go(to: target, in: animated ? pace(0.7) : 0)
        touch()
    }

    /// Pip waves beside the table on the first page.
    func welcome() {
        running?.cancel()
        pose = .welcome
        plate.jump(to: 0)
        hours.jump(to: 16)
        pressed.jump(to: 24)
        thickness.jump(to: 1)
        pot.go(to: 0, in: pace(0.4), curve: .fall)
        panel.go(to: 0, in: pace(0.7))
        aside.jump(to: 0)
        touch()
    }

    // MARK: Helpers

    private func begin(_ new: Moment, _ steps: @escaping () async -> Void) {
        running?.cancel()
        moment = new
        touch()
        running = Task {
            await steps()
            guard !Task.isCancelled else { return }
            moment = .none
            touch()
        }
    }

    private func standNew(hours length: Int) {
        startedAt = nil
        gust.jump(to: 0)
        shift.jump(to: 0)
        hours.jump(to: Double(length))
        aside.jump(to: -1)
        aside.go(to: 0, in: pace(0.7), curve: .out)
    }

    private func applyLight(in seconds: Double, burning: Bool? = nil) {
        let burns = burning ?? isBurning
        // In the light look the candle burns in daylight.
        let candleTarget = burns ? (followsCandle || isDark ? 1 : 0.14) : 0
        let duskTarget = !burns && isDark ? 1.0 : 0
        if candlelight.to != candleTarget || seconds == 0 { candlelight.go(to: candleTarget, in: seconds) }
        if dusk.to != duskTarget || seconds == 0 { dusk.go(to: duskTarget, in: seconds) }
    }

    /// Set by `RootView`: the look "With the candle" is on, so a burning candle makes it dark.
    @ObservationIgnored var followsCandle = true

    private func restingPose(_ now: Date) -> PipPose {
        let hour = Calendar.current.component(.hour, from: now)
        return hour >= 23 || hour < 6 ? .asleep : .watch
    }

    private func pace(_ seconds: Double) -> Double { isMoving ? seconds : 0 }

    private func rest(_ seconds: Double) async {
        try? await Task.sleep(for: .seconds(isMoving ? seconds : min(seconds, 0.35)))
    }

    private func touch() { changes &+= 1 }

    private static func glide(from value: Double, in seconds: Double, after delay: Double = 0) -> Glide {
        var glide = Glide(value)
        glide.go(to: 0, in: seconds, after: delay)
        return glide
    }
}
