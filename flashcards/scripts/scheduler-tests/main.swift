// Runs the SM-2 scheduler against fixed dates and the CSV reader against awkward files. Built and run by scripts/test-scheduler.sh.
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

expect(Scheduler.shortLabel(days(1) - 60) == "1d", "a minute under a day -> 1d")
expect(Scheduler.shortLabel(days(0.5)) == "12h", "half a day -> 12h")

print("Today's cards")
var utc = Calendar(identifier: .gregorian)
utc.timeZone = TimeZone(identifier: "UTC")!
let morning = utc.date(from: DateComponents(year: 2027, month: 3, day: 10, hour: 8))!
let noon = morning.addingTimeInterval(4 * 3_600)
let night = morning.addingTimeInterval(13 * 3_600)
@MainActor func today(_ state: ReviewState, _ grade: Grade?, reviewed: Date?, at now: Date) -> Bool {
    Scheduler.isForToday(due: state.due, lastReviewed: reviewed, lastGrade: grade, now: now, calendar: utc)
}
let cram = Scheduler.review(.new(for: .fast), grade: .gotIt, algorithm: .fast, now: morning)
expect(today(.new(for: .fast), nil, reviewed: nil, at: noon), "a new card is for today")
expect(!today(cram, .gotIt, reviewed: morning, at: noon), "fast review: a card you got is not back at noon")
expect(today(cram, .gotIt, reviewed: morning, at: night), "it is back once its half day has passed")
let again = Scheduler.review(.new(for: .general), grade: .notQuite, algorithm: .general, now: noon)
expect(today(again, .notQuite, reviewed: noon, at: noon), "a missed card stays in today")
let evening = ReviewState(ease: 2.5, intervalDays: 6, reps: 2, lapses: 0, due: night)
expect(today(evening, .gotIt, reviewed: morning.addingTimeInterval(-days(6)), at: morning), "a card due tonight counts from the morning")

print("Card files")
@MainActor func pairs(_ text: String) -> [String] { CSV.parse(text).map { "\($0.front)|\($0.back)" } }
expect(pairs("hola,hello\ngato,cat\n") == ["hola|hello", "gato|cat"], "commas")
expect(pairs("hola;hello, hi\r\ngato;cat\r\n") == ["hola|hello, hi", "gato|cat"], "semicolons with Windows line ends and a comma in the text")
expect(pairs("gato,cat,animals\nsol,sun,nature") == ["gato|cat", "sol|sun"], "a third column is left out")
expect(pairs("hola\thello, hi\n") == ["hola|hello, hi"], "tabs keep commas in the text")
expect(pairs("\"a, b\",\"line one\nline two\"\nc,d") == ["a, b|line one\nline two", "c|d"], "a line break inside quotes stays in its card")
expect(pairs("\"say \"\"hi\"\"\",greeting") == ["say \"hi\"|greeting"], "doubled quotes")
expect(pairs("5\" pipe,12 cm\nnext,row") == ["5\" pipe|12 cm", "next|row"], "an inch mark is not a quote")
let odd = [CSVRow(front: "a;b", back: "x\n\"y\", z"), CSVRow(front: "c", back: "d")]
expect(CSV.parse(CSV.make(odd)) == odd, "an exported deck reads back the same")
expect(pairs("Front,Back\ncat,gato") == ["cat|gato"], "the names of the columns are not a card")
expect(pairs("front,gato\nback,casa") == ["front|gato", "back|casa"], "the word front can be a card")
expect(CSV.decode(Data([0xEF, 0xBB, 0xBF]) + Data("é,e".utf8)) == "é,e", "a UTF-8 file with a byte order mark")
expect(CSV.decode("é,e".data(using: .utf16)!) == "é,e", "a UTF-16 file")
expect(CSV.decode(Data([0xE9, 0x2C, 0x65])) == "é,e", "an old Windows file")

print("Perfect run used by onboarding")
let run = Scheduler.perfectRun(.general, reviews: 5)
expect(run == [1, 6, 15, 37.5, 93.75], "1, 6, 15, 37.5, 93.75 days (got \(run))")

print(failures == 0 ? "All logic checks passed" : "\(failures) check(s) failed")
exit(failures == 0 ? 0 : 1)
