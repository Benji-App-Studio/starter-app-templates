import Foundation

/// Plain words for points on the 0–10 scale, the usual anchors of a numeric rating.
enum PainWords {
    static func label(_ level: Int) -> String {
        switch level {
        case 0: "No pain"
        case 1...3: "Mild"
        case 4...6: "Moderate"
        case 7...9: "Severe"
        default: "Worst"
        }
    }
}
