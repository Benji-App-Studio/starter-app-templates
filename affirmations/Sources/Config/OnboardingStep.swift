import Foundation

struct OnboardingStep: Identifiable, Hashable {
    let id: String
    let kind: OnboardingKind
    /// ", {name}" is filled with the person's name, or dropped when there is none.
    let title: String
    let subtitle: String
    var options: [OnboardingOption] = []
    var canSkip = false

    func title(name: String) -> String {
        title.replacingOccurrences(of: ", {name}", with: name.isEmpty ? "" : ", \(name)")
    }
}
