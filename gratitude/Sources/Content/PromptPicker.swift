import Foundation

/// Chooses journal prompts: one steady prompt per day, leaning on the person's focus areas.
enum PromptPicker {
    /// Prompts that match the focuses, plus the general ones. Everything when nothing was picked.
    static func pool(for focuses: [Focus]) -> [JournalPrompt] {
        guard !focuses.isEmpty else { return PromptLibrary.all }
        return PromptLibrary.all.filter { prompt in
            guard let focus = prompt.focus else { return true }
            return focuses.contains(focus)
        }
    }

    /// The same prompt all day, a new one tomorrow.
    static func today(for focuses: [Focus], date: Date = .now, calendar: Calendar = .current) -> JournalPrompt {
        let pool = pool(for: focuses)
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        return pool[day % pool.count]
    }

    /// Any other prompt from the pool, for "New Prompt".
    static func another(than current: String, for focuses: [Focus]) -> JournalPrompt {
        let pool = pool(for: focuses).filter { $0.text != current }
        return pool.randomElement() ?? today(for: focuses)
    }
}
