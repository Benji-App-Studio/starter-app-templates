import Foundation

/// The four feature steps after the welcome, each with its animated mockup.
enum FeatureSlide: String, Hashable {
    case record, review, together, journey

    var title: String {
        switch self {
        case .record: "Record your progress"
        case .review: "Review every week, month and year"
        case .together: "Keep pace with a rival"
        case .journey: "Enjoy the journey"
        }
    }

    var message: String {
        switch self {
        case .record: "Tap a card to log a glass, a page or a walk. Your streak grows by itself."
        case .review: "Clear reports show what is working, so you can keep it up."
        case .together: "Race your own past weeks and beat your best."
        case .journey: "Every finished habit is a small win. Watch them add up."
        }
    }
}
