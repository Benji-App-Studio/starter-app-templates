import SwiftUI

/// The running fast, or the way to start one. While it runs, the glass cover stands over the plate.
struct FastingCard: View {
    @Environment(AppModel.self) private var model
    @State private var isOpen = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("Fasting \(FastingPlan(hours: model.fastingHours).title)")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                RoundButton(title: "Change the fasting plan", symbol: "slider.horizontal.3", fill: Theme.inset) { isOpen = true }
            }
            if let start = model.fastStart {
                TimelineView(.periodic(from: .now, by: 30)) { timeline in running(since: start, now: timeline.date) }
                Button("End the fast") { model.fastStart = nil }.buttonStyle(.chip)
            } else {
                Text("Berry puts the cover on the plate and tells you when \(model.fastingHours.counted("hour")) are over.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.body)
                Button("Start now") { model.fastStart = .now }.buttonStyle(.strongChip)
            }
        }
        .card()
        .sensoryFeedback(.impact, trigger: model.fastStart)
        .sheet(isPresented: $isOpen) { FastingSheet() }
    }

    private func running(since start: Date, now: Date) -> some View {
        let length = Double(model.fastingHours) * 3600
        let passed = max(0, now.timeIntervalSince(start))
        let isDone = passed >= length
        return VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(isDone ? "\(Self.text(passed)). Your hours are over, eat when you are ready." : "\(Self.text(passed)) done, \(Self.text(length - passed)) to go")
                .font(Theme.Typeface.strong.monospacedDigit())
                .foregroundStyle(Theme.ink)
            ShareBar(share: passed / length, color: Theme.water, height: 10)
            Text("Started \(Self.moment(start)), ends \(Self.moment(start.addingTimeInterval(length)))")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.muted)
        }
        .accessibilityElement(children: .combine)
    }

    private static func text(_ seconds: Double) -> String {
        let minutes = Int(seconds / 60)
        return minutes < 60 ? "\(minutes) min" : "\(minutes / 60) h \(minutes % 60) min"
    }

    private static func moment(_ date: Date) -> String {
        let time = date.formatted(date: .omitted, time: .shortened)
        return Calendar.current.isDateInToday(date) ? time : "\(date.formatted(.dateTime.weekday(.abbreviated))) \(time)"
    }
}
