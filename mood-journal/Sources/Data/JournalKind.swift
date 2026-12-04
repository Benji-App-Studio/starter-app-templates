import SwiftUI

/// The three guided journals. Their prompts live in `JournalConfig`.
enum JournalKind: String, CaseIterable, Identifiable {
    case gratitude, anxiety, worry

    var id: String { rawValue }

    var title: String {
        switch self {
        case .gratitude: "Foster Gratitude"
        case .anxiety: "Ease Anxiety"
        case .worry: "Release Worry"
        }
    }

    var subtitle: String {
        switch self {
        case .gratitude: "Make time for appreciation."
        case .anxiety: "Shed light on your triggers."
        case .worry: "Let go of the day's stressors."
        }
    }

    var symbol: String {
        switch self {
        case .gratitude: "heart.fill"
        case .anxiety: "wind"
        case .worry: "leaf.fill"
        }
    }

    var tint: Color {
        switch self {
        case .gratitude: Theme.Tint.rose
        case .anxiety: Theme.Tint.sky
        case .worry: Theme.Tint.sage
        }
    }

    var ink: Color {
        switch self {
        case .gratitude: Theme.Tint.roseInk
        case .anxiety: Theme.Tint.skyInk
        case .worry: Theme.Tint.sageInk
        }
    }

    var prompts: [String] { JournalConfig.prompts[self] ?? [] }
}
