import Foundation

/// The parent's relationship to the baby, asked in onboarding.
enum Relationship: String, CaseIterable, Identifiable {
    case mother, father, family, nanny, other, unsaid

    var id: String { rawValue }

    var title: String {
        switch self {
        case .unsaid: "Prefer not to say"
        default: rawValue.capitalized
        }
    }
}
