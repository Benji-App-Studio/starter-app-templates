import Foundation

/// Reading and writing the comma-separated lists in `AppModel.answers`.
enum OnboardingAnswers {
    static func list(_ value: String?) -> [String] {
        (value ?? "").split(separator: ",").map(String.init).filter { !$0.isEmpty }
    }

    /// The list with `id` added or removed, stored in the order it was picked.
    static func toggling(_ id: String, in list: [String]) -> String {
        let next = list.contains(id) ? list.filter { $0 != id } : list + [id]
        return next.joined(separator: ",")
    }
}
