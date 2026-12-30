import Foundation

/// "I configure my substitutes": what the person uses instead, tracked for cost only.
nonisolated enum SubstituteKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case gum, lozenge, patch, eCigarette

    var id: String { rawValue }

    var title: String {
        switch self {
        case .gum: "My gums"
        case .lozenge: "My lozenges"
        case .patch: "My patches"
        case .eCigarette: "My e-cigarette"
        }
    }

    /// For "Why use …?".
    var withArticle: String {
        switch self {
        case .gum: "gum"
        case .lozenge: "lozenges"
        case .patch: "patches"
        case .eCigarette: "an e-cigarette"
        }
    }

    var art: Art {
        switch self {
        case .gum: .subGum
        case .lozenge: .subLozenge
        case .patch: .subPatchonly
        case .eCigarette: .subEcig
        }
    }

    /// "Why track it?" — about cost and routine, not dosing advice.
    var why: String {
        switch self {
        case .gum: "Gum keeps your mouth busy when a craving shows up. Logging what a pack costs keeps your savings honest."
        case .lozenge: "Lozenges are easy to carry everywhere. Track what they cost so your money saved stays accurate."
        case .patch: "Patches are part of many plans. Add what a box costs and how many you use, and the cost comes off your savings."
        case .eCigarette: "If you use an e-cigarette, track your refills. Your savings will show the real difference."
        }
    }

    /// Strength labels as printed on the pack; recorded, never recommended.
    var strengths: [String] {
        switch self {
        case .gum, .lozenge: ["1 mg", "2 mg", "4 mg"]
        case .patch: ["7 mg", "14 mg", "21 mg"]
        case .eCigarette: ["0 mg", "3 mg", "6 mg", "12 mg"]
        }
    }

    var packSizes: [Int] {
        switch self {
        case .gum, .lozenge: [96, 105, 210]
        case .patch: [7, 14, 28]
        case .eCigarette: [1, 5, 10]
        }
    }
}
