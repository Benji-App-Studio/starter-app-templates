import Foundation

/// The page for a doctor, as plain text.
enum CycleReport {
    static func text(_ diary: Diary) -> String {
        let book = diary.book
        var lines = ["\(AppConfig.name), cycle report of \(book.today.full)", ""]
        if !book.recentLengths.isEmpty { lines.append("Cycle, average of the last \(book.recentLengths.count): \(book.averageCycle.days)") }
        lines.append("Bleeding, average: \(book.averagePeriod.days)")
        if let low = book.recentLengths.min(), let high = book.recentLengths.max(), book.recentLengths.count > 1 { lines.append("Shortest and longest: \(low) and \(high.days)") }
        lines += ["", "Periods, newest first:"]
        for cycle in book.cycles.reversed() {
            lines.append("- \(cycle.start.full), \(cycle.periodLength.days)\(cycle.length.map { ", cycle \($0.days)" } ?? ", cycle not over yet")")
        }
        let often = diary.oftenSymptoms(since: book.today - 89)
        if !often.isEmpty {
            lines += ["", "Symptoms in the last 90 days:"]
            lines += often.map { "- \($0.symptom.title): \($0.days.days)" }
        }
        lines += ["", "Written down by hand. Not a diagnosis."]
        return lines.joined(separator: "\n")
    }
}
