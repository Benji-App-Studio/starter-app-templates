import SwiftUI

/// The four phases of the reference's legend, plus ovulation day itself.
enum CyclePhase: String, Sendable {
    case period, follicular, fertile, ovulation, luteal

    var title: String {
        switch self {
        case .period: "Period"
        case .follicular: "Follicular phase"
        case .fertile: "Fertile window"
        case .ovulation: "Ovulation day"
        case .luteal: "Luteal phase"
        }
    }

    var color: Color {
        switch self {
        case .period: Theme.Phase.period
        case .follicular: Theme.Phase.follicular
        case .fertile: Theme.Phase.fertile
        case .ovulation: Theme.Phase.ovulation
        case .luteal: Theme.Phase.luteal
        }
    }

    /// A short plain explanation shown on the cycle-day sheet and Today.
    var explanation: String {
        switch self {
        case .period:
            "Your body is shedding the lining of the uterus. Energy can dip, so rest, warmth and water help."
        case .follicular:
            "Estrogen is rising as your body gets an egg ready. Many people feel more energy and a brighter mood."
        case .fertile:
            "The days around ovulation, when pregnancy is most likely. You may notice clearer, stretchy discharge."
        case .ovulation:
            "An egg is released today. This is the most fertile day of your cycle."
        case .luteal:
            "Progesterone rises after ovulation. Bloating, tender breasts or mood changes can show up before your period."
        }
    }
}
