import Foundation

/// The status shown at the top of Activity, earned with points (one per minute stretched).
enum StatusLevel: Int, CaseIterable {
    case explorer, junior, regular, devoted, master

    var title: String {
        switch self {
        case .explorer: "Explorer"
        case .junior: "Junior"
        case .regular: "Regular"
        case .devoted: "Devoted"
        case .master: "Master"
        }
    }

    var threshold: Int {
        switch self {
        case .explorer: 0
        case .junior: 60
        case .regular: 200
        case .devoted: 500
        case .master: 1200
        }
    }

    static func level(for points: Int) -> StatusLevel {
        allCases.last { points >= $0.threshold } ?? .explorer
    }

    var next: StatusLevel? { StatusLevel(rawValue: rawValue + 1) }
}
