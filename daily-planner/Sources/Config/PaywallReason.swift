import Foundation

/// What the person tapped before the plans opened. The page says it in its first line.
enum PaywallReason: String, Identifiable {
    case start, settings, repeats, alerts, signs

    var id: String { rawValue }

    var title: String {
        switch self {
        case .start, .settings, .repeats: "Hang it once. It comes back by itself."
        case .alerts: "Reminded exactly when you want."
        case .signs: "A sign for each thing you do."
        }
    }

    var text: String {
        switch self {
        case .start, .settings: "With Pro, the things you do again and again are already on the line."
        case .repeats: "Repeats are part of Pro: every day, every week or every month."
        case .alerts: "Your own alerts are part of Pro: as many as you like, any time before."
        case .signs: "All \(TaskSymbols.all.count) signs are part of Pro."
        }
    }
}
