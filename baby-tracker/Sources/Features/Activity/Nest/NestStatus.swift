import Foundation

/// What the nest shows for a profile right now: who sits in it, the words under it and the one action.
struct NestStatus: Equatable {
    enum Scene: Hashable { case egg, awake, asleep, parent }

    enum Action: Equatable {
        case fallAsleep, wakeUp, arrive, checkIn
    }

    /// After this long without a logged sleep "awake for" says more about the logging than about the baby.
    private static let longestWake: TimeInterval = 18 * 3600

    let scene: Scene
    let title: String
    let line: String
    var action: Action?

    static func baby(_ baby: Baby, sleeps: [LogEntry], lastFeed: LogEntry?, nap: Reminder?, tracksSleep: Bool, now: Date) -> NestStatus {
        let age = Format.age(birth: baby.birthDate, isBorn: baby.isBorn, now: now)
        guard baby.isBorn else {
            return NestStatus(scene: .egg, title: age, line: baby.birthDate.timeIntervalSince(now) < 14 * 86_400 ? "\(baby.name) could be here any day" : "\(baby.name) is on the way", action: .arrive)
        }
        if let running = sleeps.first(where: \.isRunning) {
            return NestStatus(scene: .asleep, title: title("Asleep", for: running.duration(at: now), new: "Just fell asleep"),
                              line: "Since \(Format.time(running.start))", action: .wakeUp)
        }
        let fed = lastFeed.map { "Last feed \(Format.ago($0.start, now: now))" }
        guard tracksSleep else {
            return NestStatus(scene: .awake, title: "Hello, \(baby.name)", line: fed ?? age)
        }
        guard let woke = sleeps.map({ $0.finish(at: now) }).max(), now.timeIntervalSince(woke) < longestWake else {
            return NestStatus(scene: .awake, title: "Hello, \(baby.name)", line: fed ?? age, action: .fallAsleep)
        }
        return NestStatus(scene: .awake, title: title("Awake", for: now.timeIntervalSince(woke), new: "Just woke up"),
                          line: plan(nap, sleeps: sleeps, now: now) ?? "Woke up at \(Format.time(woke))", action: .fallAsleep)
    }

    static func parent(name: String, today: [LogEntry], tracksMood: Bool) -> NestStatus {
        let mood = today.first { $0.kind == .mood }?.subtype.flatMap(Mood.init)
        let line = mood.map { "You felt \($0.title.lowercased()) today" } ?? "You count too. A minute is enough."
        return NestStatus(scene: .parent, title: name.isEmpty ? "Hello" : "Hello, \(name)", line: line, action: tracksMood ? .checkIn : nil)
    }

    /// "Asleep for 1h 20m", without a "0m" in the first minute.
    private static func title(_ state: String, for time: TimeInterval, new: String) -> String {
        time < 60 ? new : "\(state) for \(Format.duration(time, showSeconds: false))"
    }

    /// The next nap, only from a plan the parent made.
    private static func plan(_ nap: Reminder?, sleeps: [LogEntry], now: Date) -> String? {
        guard let nap else { return nil }
        return switch NapPlan.status(for: nap, sleeps: sleeps, now: now) {
        case .next(let date): "Next nap at \(Format.time(date))"
        case .overdue(let date): "Nap planned for \(Format.time(date))"
        case .sleeping, .done: nil
        }
    }
}
