import Foundation

/// The event templates on "Add event".
nonisolated enum CareEventKind: String, CaseIterable, Identifiable, Sendable {
    case custom, vet, grooming, vaccination, medicine, walk

    var id: String { rawValue }

    var title: String {
        switch self {
        case .custom: "Create your own"
        case .vet: "Visit the vet"
        case .grooming: "Grooming"
        case .vaccination: "Vaccinations"
        case .medicine: "Give medicine"
        case .walk: "Group walk"
        }
    }

    var symbol: String {
        switch self {
        case .custom: "plus"
        case .vet: "stethoscope"
        case .grooming: "scissors"
        case .vaccination: "syringe"
        case .medicine: "pills"
        case .walk: "figure.walk"
        }
    }

    /// The usual repeat for a new event of this kind.
    var defaultRepeat: EventRepeat {
        switch self {
        case .medicine: .daily
        case .vaccination: .yearly
        default: .none
        }
    }
}
