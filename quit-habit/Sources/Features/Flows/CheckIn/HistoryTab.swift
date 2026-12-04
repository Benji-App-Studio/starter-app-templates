import Foundation

enum HistoryTab: String, CaseIterable, Identifiable {
    case emotions, confidence

    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}
