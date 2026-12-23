import Foundation

/// The big cards on the Classes tab.
enum ClassCategory: String, CaseIterable, Identifiable, Codable, Sendable {
    case flexibility, mobility, splits, backCare, desk, recovery, relax

    var id: String { rawValue }

    var title: String {
        switch self {
        case .flexibility: "Flexibility"
        case .mobility: "Mobility"
        case .splits: "Splits"
        case .backCare: "Back care"
        case .desk: "Desk breaks"
        case .recovery: "Recovery"
        case .relax: "Relax and sleep"
        }
    }

    var blurb: String {
        switch self {
        case .flexibility: "Long holds that add range, a little at a time"
        case .mobility: "Moving stretches for stiff joints"
        case .splits: "Step by step toward front and middle splits"
        case .backCare: "Gentle relief for a tight or achy back"
        case .desk: "Short resets for long days sitting"
        case .recovery: "After a run, a ride or the gym"
        case .relax: "Slow, quiet stretches before bed"
        }
    }

    /// The pose drawn on the category card.
    var art: String {
        switch self {
        case .flexibility: "noa-forward-fold"
        case .mobility: "noa-cat"
        case .splits: "noa-front-split"
        case .backCare: "noa-child-pose"
        case .desk: "noa-neck-stretch"
        case .recovery: "noa-low-lunge"
        case .relax: "noa-knees-to-chest"
        }
    }
}
