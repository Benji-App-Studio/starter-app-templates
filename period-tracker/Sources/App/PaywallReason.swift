import Foundation

/// What the person wanted when the plans opened. The page names it.
enum PaywallReason: String {
    case general, routine, report

    var title: String {
        switch self {
        case .general: "More with Pro"
        case .routine: "All routines with Posy"
        case .report: "A page for your doctor"
        }
    }
    var text: String {
        switch self {
        case .general: PaywallConfig.freeLine
        case .routine: "The one against cramps is free. Pro opens the others."
        case .report: "Your dates, averages and symptoms as one text that you can send."
        }
    }
}
