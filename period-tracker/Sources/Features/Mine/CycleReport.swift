import Foundation

/// The words of the cycle report: the insight line and the plain-text export.
enum CycleReport {
    static func insight(math: CycleMath) -> String {
        guard math.hasData else {
            return "Log your period and \(AppConfig.name) will start learning your rhythm."
        }
        guard let variation = math.variation else {
            return "Your cycles are about \(math.averageCycle) days. Each period you log makes predictions closer to you."
        }
        if variation <= 7 {
            return "Your cycles are regular: the shortest and longest are \(variation == 1 ? "1 day" : "\(variation) days") apart, around \(math.averageCycle). Predictions should land within a day or two."
        }
        return "Your shortest and longest cycles are \(variation) days apart, more than usual. Stress, travel and sleep can do this; if it keeps happening, mention it to your doctor."
    }

    /// A summary to paste into a message or show a doctor.
    static func text(math: CycleMath, logs: [DayLog]) -> String {
        let date = Date.FormatStyle.dateTime.year().month(.abbreviated).day()
        var lines = [
            "\(AppConfig.name) cycle report, \(Date.now.formatted(date))",
            "",
            "Average cycle: \(math.averageCycle) days",
            "Average period: \(math.averagePeriod) days",
        ]
        if let variation = math.variation {
            lines.append("Shortest to longest cycle: \(variation) days")
        }
        if let next = math.nextStart {
            lines.append("Next period expected: \(next.formatted(date))")
        }
        lines += ["", "Periods:"]
        for (index, span) in math.periods.enumerated().reversed() {
            let cycle = index < math.cycleLengths.count ? ", cycle \(math.cycleLengths[index]) days" : ""
            lines.append("• \(span.start.formatted(date)), \(span.length) days\(cycle)")
        }
        let since = DayKey.add(-89, to: .now)
        var tally: [String: Int] = [:]
        for log in logs where log.day >= since {
            for logged in log.symptoms { tally[logged.id, default: 0] += 1 }
        }
        if !tally.isEmpty {
            lines += ["", "Symptoms, last 90 days:"]
            for (id, days) in tally.sorted(by: { $0.value > $1.value }) {
                lines.append("• \(CycleConfig.symptom(id)?.title ?? id): \(days) days")
            }
        }
        return lines.joined(separator: "\n")
    }
}
