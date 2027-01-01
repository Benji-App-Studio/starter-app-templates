import Foundation

struct QuizOption: Identifiable, Hashable {
    let id: String
    let label: String
    /// A short line under the label, where the label alone can be read in two ways.
    var detail: String?

    init(_ id: String, _ label: String, _ detail: String? = nil) {
        self.id = id
        self.label = label
        self.detail = detail
    }

    static let yesNo = [QuizOption("yes", "Yes"), QuizOption("no", "No")]
}
