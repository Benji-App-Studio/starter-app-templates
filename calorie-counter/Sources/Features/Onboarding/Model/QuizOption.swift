import Foundation

struct QuizOption: Identifiable, Hashable {
    let id: String
    let label: String

    init(_ id: String, _ label: String) {
        self.id = id
        self.label = label
    }

    /// Options whose id is a slug of the label.
    static func list(_ labels: String...) -> [QuizOption] {
        labels.map { QuizOption($0.lowercased().filter { $0.isLetter || $0.isNumber }, $0) }
    }

    static let yesNo = [QuizOption("yes", "Yes"), QuizOption("no", "No")]
}
