import SwiftData
import SwiftUI

/// The one long breath out: the last time in seconds on a brass rule, next to the first one.
struct LongestBreathCard: View {
    @Query(sort: \BreathTest.date, order: .reverse) private var tests: [BreathTest]
    @State private var showsTest = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("One long breath out").font(Theme.Typeface.headline).accessibilityAddTraits(.isHeader)
            if let last = tests.first {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(Formats.seconds(last.seconds)).font(Theme.Typeface.display.monospacedDigit())
                    Text("seconds").font(Theme.Typeface.callout)
                }
                BrassRule(seconds: last.seconds, first: tests.count > 1 ? tests.last?.seconds : nil)
                Text(comparison).font(Theme.Typeface.callout).foregroundStyle(Theme.secondary)
            } else {
                Text("See how many seconds one slow breath out takes.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            Button { showsTest = true } label: {
                Text(tests.isEmpty ? "Measure it" : "Measure again")
                    .font(Theme.Typeface.headline)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                    .background(Theme.sunk, in: .rect(cornerRadius: Theme.Radius.chip))
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle(scale: 0.98))
        }
        .foregroundStyle(Theme.ink)
        .card()
        .sheet(isPresented: $showsTest) { LongBreathSheet() }
    }

    private var comparison: String {
        guard tests.count > 1, let first = tests.last, let last = tests.first else { return "Your first one. Try again in a week or two." }
        let more = last.seconds - first.seconds
        let day = first.date.formatted(date: .abbreviated, time: .omitted)
        if abs(more) < 0.05 { return "The same as the first time, on \(day)." }
        return "\(Formats.seconds(abs(more))) seconds \(more > 0 ? "longer" : "shorter") than the first time, on \(day)."
    }
}
