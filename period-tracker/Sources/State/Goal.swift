import Foundation

/// The onboarding goal. It changes what Today leads with: the period countdown, the fertile window,
/// or the pregnancy week.
enum Goal: String, CaseIterable, Identifiable, Sendable {
    case trackPeriod, conceive, pregnancy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .trackPeriod: "Track my period"
        case .conceive: "Try to conceive"
        case .pregnancy: "Track my pregnancy"
        }
    }

    var shortTitle: String {
        switch self {
        case .trackPeriod: "Period"
        case .conceive: "Conceive"
        case .pregnancy: "Pregnancy"
        }
    }

    var pose: MascotPose {
        switch self {
        case .trackPeriod: .calendar
        case .conceive: .heart
        case .pregnancy: .gift
        }
    }
}
