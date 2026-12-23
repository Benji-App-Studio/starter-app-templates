// Runs the SM-2 scheduler against fixed dates. Built and run by scripts/test-scheduler.sh.
import Foundation

var failures = 0
@MainActor func expect(_ condition: Bool, _ message: String) {
    if condition { print("  ok   \(message)") } else { failures += 1; print("  FAIL \(message)") }
}
func days(_ value: Double) -> TimeInterval { value * 86_400 }

let t0 = Date(timeIntervalSince1970: 1_800_000_000)

print("General preset, three correct answers")
var s = ReviewState.new(for: .general)
s = Scheduler.review(s, grade: .gotIt, algorithm: .general, now: t0)
expect(s.intervalDays == 1 && s.due == t0.addingTimeInterval(days(1)), "first review: due in 1 day")
s = Scheduler.review(s, grade: .gotIt, algorithm: .general, now: s.due!)
expect(s.intervalDays == 6, "second review: 6 days")
let beforeThird = s.due!
s = Scheduler.review(s, grade: .gotIt, algorithm: .general, now: beforeThird)
expect(s.intervalDays == 15, "third review: 6 x 2.5 = 15 days (got \(s.intervalDays))")
expect(s.due == beforeThird.addingTimeInterval(days(15)), "due date follows the injected clock")

print("A miss resets the run and lowers ease")
let missed = Scheduler.review(s, grade: .notQuite, algorithm: .general, now: t0)
expect(missed.reps == 0 && missed.lapses == 1, "reps reset, lapse counted")
expect(abs(missed.ease - 2.3) < 0.0001, "ease 2.5 -> 2.3")
expect(missed.due == t0.addingTimeInterval(600), "comes back in 10 minutes")

print("Ease never drops under 1.3")
var low = ReviewState.new(for: .medical)
for _ in 0..<10 { low = Scheduler.review(low, grade: .notQuite, algorithm: .medical, now: t0) }
expect(low.ease == SchedulerParams.minEase, "ease floored at 1.3 (got \(low.ease))")

print("Intervals are capped per preset")
var long = ReviewState(ease: 2.5, intervalDays: 300, reps: 5, lapses: 0, due: t0)
long = Scheduler.review(long, grade: .gotIt, algorithm: .general, now: t0)
expect(long.intervalDays == 365, "general caps at 365 days")
var fast = ReviewState(ease: 2.0, intervalDays: 12, reps: 5, lapses: 0, due: t0)
fast = Scheduler.review(fast, grade: .gotIt, algorithm: .fast, now: t0)
expect(fast.intervalDays == 14, "fast review caps at 14 days")

print("Intervals always grow after a correct answer")
var grow = ReviewState(ease: 1.3, intervalDays: 2, reps: 3, lapses: 2, due: t0)
grow = Scheduler.review(grow, grade: .gotIt, algorithm: .medical, now: t0)
expect(grow.intervalDays >= 3, "low ease still adds at least a day (got \(grow.intervalDays))")

print("Labels")
expect(Scheduler.shortLabel(600) == "10m", "600 s -> 10m")
expect(Scheduler.shortLabel(days(6)) == "6d", "6 days -> 6d")
expect(Scheduler.shortLabel(days(90)) == "3mo", "90 days -> 3mo")

print("Perfect run used by onboarding")
let run = Scheduler.perfectRun(.general, reviews: 5)
expect(run == [1, 6, 15, 37.5, 93.75], "1, 6, 15, 37.5, 93.75 days (got \(run))")

print(failures == 0 ? "All scheduler checks passed" : "\(failures) scheduler check(s) failed")
exit(failures == 0 ? 0 : 1)
