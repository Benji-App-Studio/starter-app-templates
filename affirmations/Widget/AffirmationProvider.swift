import WidgetKit

/// A day of entries, one an hour. The line for an hour is fixed by the clock and the topic, so
/// every widget of the same topic agrees and nothing is stored.
struct AffirmationProvider: AppIntentTimelineProvider {
    private static let fallback = "I can do the next small thing."

    func placeholder(in context: Context) -> AffirmationEntry {
        AffirmationEntry(date: .now, text: Self.fallback, style: .paper)
    }

    func snapshot(for configuration: AffirmationWidgetIntent, in context: Context) async -> AffirmationEntry {
        entry(at: .now, configuration: configuration)
    }

    func timeline(for configuration: AffirmationWidgetIntent, in context: Context) async -> Timeline<AffirmationEntry> {
        let start = Calendar.current.dateInterval(of: .hour, for: .now)?.start ?? .now
        let entries = (0..<24).map { hour in
            entry(at: start.addingTimeInterval(Double(hour) * 3_600), configuration: configuration)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    private func entry(at date: Date, configuration: AffirmationWidgetIntent) -> AffirmationEntry {
        let lines = configuration.topic.lines
        guard !lines.isEmpty else {
            return AffirmationEntry(date: date, text: Self.fallback, style: configuration.style)
        }
        // A large odd step walks the list without repeating neighbours hour to hour.
        let hour = Int(date.timeIntervalSinceReferenceDate / 3_600)
        let index = (hour &* 37) % lines.count
        return AffirmationEntry(date: date, text: lines[index].text, style: configuration.style)
    }
}
