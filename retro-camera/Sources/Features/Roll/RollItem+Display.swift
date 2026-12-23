import Foundation

extension RollItem {
    var accessibilityName: String {
        let date = createdAt.formatted(date: .abbreviated, time: .shortened)
        switch kind {
        case .photo:
            let film = recipe?.preset.name ?? "Photo"
            return "\(film), \(date)"
        case .collage:
            return "Collage, \(date)"
        }
    }
}
