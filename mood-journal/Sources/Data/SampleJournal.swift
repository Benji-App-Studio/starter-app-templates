import Foundation

/// Answers for the sample guided journals, one per prompt.
enum SampleJournal {
    static func answers(_ kind: JournalKind) -> [String] {
        switch kind {
        case .gratitude:
            ["The sun on the walk to work.", "A friend who checked in.", "Finishing the week.", "Mum's soup."]
        case .anxiety:
            ["A deadline on Friday.", "My chest felt tight.", "That I'd let the team down.", "I've hit every deadline this year."]
        case .worry:
            ["Money this month.", "Some of it.", "Make a simple budget on Sunday.", "Letting the rest go for tonight."]
        }
    }
}
